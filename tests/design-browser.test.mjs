// Optional real-browser journey. Playwright is needed only for this test.
import test from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { mkdir, mkdtemp, readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { createOperatorServer } from "../adapter/operator-server.mjs";
const { chromium } = createRequire(import.meta.url)("playwright");

test("local assembly workbench across edit, inspection, recovery and small screens", async (t) => {
  await mkdir(resolve(".tmp"), { recursive: true });
  const root = await mkdtemp(resolve(".tmp/design-browser-"));
  console.log(root);
  const server = createOperatorServer({ workspaceRoot: root });
  await new Promise((r) => server.listen(0, "127.0.0.1", r));
  t.after(() => server.close());
  const browser = await chromium.launch({
    channel: "chrome",
    headless: true,
    args: ["--enable-unsafe-swiftshader"],
  });
  t.after(() => browser.close());
  const page = await browser.newPage({
    locale: "en-US",
    viewport: { width: 1340, height: 820 },
  });
  const errors = [];
  page.on("pageerror", (e) => {
    console.log(e.message);
    errors.push(e.message);
  });
  let keepEdits = false;
  page.on("dialog", (d) => (keepEdits ? d.dismiss() : d.accept()));
  page.setDefaultTimeout(30000);
  const studio = page.locator("dialog.design");
  const btn = (name) => studio.getByRole("button", { name, exact: true });
  const idle = (timeout = 30_000) =>
    studio.locator('.wb-app[aria-busy="false"]').waitFor({ timeout });
  const back = () => btn("Back").click();
  const open = async (file) => {
    await page.locator("#layout-file").setInputFiles(file);
    await idle();
  };
  const capture = async (name) => {
    await page.waitForTimeout(350);
    await page.screenshot({ path: root + "/" + name + ".png" });
    assert.equal(
      await studio.evaluate((el) => el.scrollWidth <= el.clientWidth),
      true,
    );
  };
  try {
    await page.goto("http://127.0.0.1:" + server.address().port);
    await page.locator("#wb-building").click();
    // A clean checkout compiles the native CAD executable on the first request.
    await idle(125_000);
    await studio.getByLabel("X", { exact: true }).fill("8");
    await btn("Preview change").click();
    await idle(125_000);
    await btn("Apply revision").click();
    await studio.getByLabel("Review file").selectOption("input-plan.json");
    const planDownload = page.waitForEvent("download");
    await btn("Download file").click();
    const plan = await planDownload;
    assert.equal(plan.suggestedFilename(), "input-plan.json");
    const source = JSON.parse(await readFile(await plan.path(), "utf8"));
    assert.equal(source.components[0].position.xMm, 8);
    await capture("building");
    await back();
    await page.locator("#wb-example").click();
    await idle();
    await capture("example");
    await studio.locator("[data-instance=i4]").click();
    await studio.getByLabel("Show envelopes").uncheck();
    assert.equal(await studio.locator("[data-instance]").count(), 3);
    assert.equal(
      await studio.locator("[data-instance=i1]").getAttribute("aria-pressed"),
      "true",
    );
    await studio.getByLabel("Show envelopes").check();
    await studio.locator("[data-instance=i2]").click();
    await studio.getByLabel("X", { exact: true }).fill("10");
    keepEdits = true;
    await btn("Changes").click();
    assert.equal(
      await studio.getByLabel("X", { exact: true }).inputValue(),
      "10",
    );
    keepEdits = false;
    await studio.getByLabel("New value").fill("9");
    await studio.getByRole("combobox", { name: "Parameter" }).selectOption("2");
    await studio.getByLabel("New value").fill("26");
    await studio
      .locator("summary")
      .filter({ hasText: "Review a proposed edit" })
      .click();
    const proposal = page.waitForEvent("download");
    await btn("Download proposed changes").click();
    const proposed = root + "/proposal.json";
    await (await proposal).saveAs(proposed);
    assert.equal(JSON.parse(await readFile(proposed)).actions.length, 3);
    await btn("Preview change").click();
    await btn("Cancel").click();
    await studio
      .locator("summary")
      .filter({ hasText: "Review a proposed edit" })
      .click();
    await studio.getByLabel("Proposal JSON").setInputFiles(proposed);
    await btn("Apply revision").waitFor();
    assert.match(await studio.innerText(), /24 → 26/);
    await btn("Cancel").click();
    assert.equal(
      await studio.getByLabel("X", { exact: true }).inputValue(),
      "6",
    );
    await btn("Inspect").click();
    await studio.getByLabel("Second instance").selectOption("i3");
    await btn("Measure & remember").click();
    await btn("Download observation").waitFor();
    assert.match(await studio.innerText(), /72 mm/);
    await capture("inspection");
    // Save both side gaps so the comparison includes secondary effects.
    for (const key of ["i2", "i3"]) {
      await studio.locator("[data-instance=" + key + "]").click();
      await studio.getByLabel("Second instance").selectOption("i4");
      await btn("Measure & remember").click();
      await idle();
    }
    await studio.locator("[data-instance=i2]").click();
    await studio.getByLabel("Second instance").selectOption("i3");
    await studio
      .getByLabel("Purpose", { exact: true })
      .selectOption("clearance");
    await studio.getByLabel("Minimum · mm").fill("70");
    await btn("Measure & remember").click();
    await btn("Compare moves to target").click();
    await btn("Preview · Split equally").waitFor();
    assert.equal(
      await studio
        .locator(".d-comparison strong", { hasText: /^5 mm$/ })
        .count(),
      2,
    );
    assert.match(await studio.innerText(), /Current design/);
    await capture("compare");
    await studio
      .locator("summary")
      .filter({ hasText: "Test independent offsets" })
      .click();
    await studio.getByLabel("Offset per part").fill("0.25");
    await btn("Run trials").click();
    assert.match(await studio.innerText(), /71.5 mm/);
    assert.match(await studio.innerText(), /69.5 mm · outside/);
    await capture("trials");
    await btn("Keep current design").click();
    await btn("Compare moves to target").click();
    await btn("Preview · Split equally").waitFor();
    const groupFile = root + "/alternatives.json";
    const groupDownload = page.waitForEvent("download");
    await btn("Download alternatives").click();
    await (await groupDownload).saveAs(groupFile);
    await btn("Cancel").click();
    await btn("Edit").click();
    await studio
      .locator("summary")
      .filter({ hasText: "Review a proposed edit" })
      .click();
    await studio.getByLabel("Proposal JSON").setInputFiles(groupFile);
    await studio.getByLabel("Reason for choice").fill("Preserve symmetry");
    await btn("Preview · Split equally").click();
    await btn("Apply revision").waitFor();
    assert.match(await studio.innerText(), /86 → 85/);
    await btn("Apply revision").click();
    await btn("Changes").click();
    assert.match(await studio.innerText(), /Preserve symmetry/);
    await studio
      .locator("summary")
      .filter({ hasText: "Preserve symmetry" })
      .click();
    await btn("Download compared proposals").waitFor();
    await capture("choice");
    await btn("Undo").click();
    await idle();
    await btn("Edit").click();
    assert.equal(
      await studio.getByLabel("X", { exact: true }).inputValue(),
      "6",
    );
    await studio.getByLabel("X", { exact: true }).fill("10");
    await btn("Preview change").click();
    await btn("Apply revision").waitFor();
    assert.match(await studio.innerText(), /72 → 68 mm/);
    assert.match(await studio.innerText(), /short by 2 mm/);
    await capture("consequence");
    await btn("Apply revision").click();
    await btn("Inspect").click();
    await btn("Measure & remember").click();
    await idle();
    await btn("Changes").click();
    assert.doesNotMatch(
      await studio.innerText(),
      /Measurement needed|Measure again/,
    );
    assert.match(await studio.innerText(), /68 mm/);
    const reviewed = root + "/reviewed.json";
    const verifiedDownload = page.waitForEvent("download");
    await btn("Save design").click();
    await (await verifiedDownload).saveAs(reviewed);
    await back();
    await page.reload();
    await open(reviewed);
    await studio.locator("[data-instance=i2]").click();
    await btn("Inspect").click();
    await btn("Download observation").waitFor();
    assert.match(await studio.innerText(), /68 mm/);
    await capture("recovered");
    await studio.getByLabel("Purpose", { exact: true }).selectOption("observe");
    await btn("Measure & remember").click();
    await idle();
    assert.equal(
      await studio.getByLabel("Purpose", { exact: true }).inputValue(),
      "clearance",
    );
    await btn("Changes").click();
    assert.match(await studio.innerText(), /short by 2 mm/);
    await btn("Inspect").click();
    await studio.getByLabel("Purpose", { exact: true }).selectOption("axisGap");
    await studio.getByLabel("Goal name").fill("Leg span");
    await studio.getByLabel("Gap axis").selectOption("x");
    await studio.getByLabel("Required footprint").fill("6, 1, 53, 23");
    await btn("Measure & remember").click();
    await idle();
    assert.match(await studio.innerText(), /X gap · 68 mm/);
    await btn("Edit").click();
    await studio
      .locator("summary")
      .filter({ hasText: "Make a local variant" })
      .click();
    await studio.getByLabel("New part identifier").fill("left-leg");
    await studio
      .locator("summary")
      .filter({ hasText: "Name this dimension" })
      .click();
    await studio.getByLabel("Dimension name").fill("Left leg width");
    await studio.getByLabel("New value").fill("9");
    await btn("Preview change").click();
    await btn("Apply revision").click();
    await btn("Left leg width · mm").waitFor();
    assert.match(await studio.innerText(), /left-leg/);
    await capture("variant");
    await back();
    await open("fixtures/reference-extrusion.profile.json");
    await studio.getByLabel("New value").fill("12");
    await studio.getByLabel("Z", { exact: true }).fill("5");
    await btn("Preview change").click();
    await btn("Apply revision").click();
    await btn("Undo").click();
    await idle();
    assert.equal(await studio.getByLabel("New value").inputValue(), "8");
    await btn("Redo").click();
    await idle();
    const download = page.waitForEvent("download");
    await btn("Save design").click();
    const file = root + "/saved.design.json";
    await (await download).saveAs(file);
    const data = JSON.parse(await readFile(file));
    assert.equal(data.changes[0].actions.length, 2);
    await back();
    await page.reload();
    await open(file);
    assert.equal(await studio.getByLabel("New value").inputValue(), "12");
    assert.equal(
      await studio.getByLabel("Z", { exact: true }).inputValue(),
      "5",
    );
    await btn("Changes").click();
    await btn("Original").click();
    await idle();
    await btn("Edit").click();
    assert.equal(await studio.getByLabel("New value").inputValue(), "8");
    await back();
    await page.locator("#layout-file").setInputFiles({
      name: "snapshot.json",
      mimeType: "application/json",
      buffer: Buffer.from(
        JSON.stringify({
          schema: "vectie.moonmold.assembly.v1",
          instances: [{ part: "stand" }],
        }),
      ),
    });
    await page
      .locator("#wb-error")
      .filter({ hasText: "unresolved definitions" })
      .waitFor();
    await page
      .locator("#layout-file")
      .setInputFiles("fixtures/reference-separation.layout.json");
    await page.locator("#wb-export").click();
    await page.getByRole("button", { name: "Continue in design" }).click();
    await idle();
    await btn("Inspect").click();
    await btn("Measure & remember").click();
    await btn("Download observation").waitFor();
    assert.match(await studio.innerText(), /5 mm/);
    await back();
    await page.setViewportSize({ width: 390, height: 844 });
    await open("ui/workbench/design/example.json");
    await capture("mobile");
    await studio.getByLabel("Z", { exact: true }).fill("29");
    await btn("Preview change").click();
    await studio
      .locator("summary")
      .filter({ hasText: "Unchecked neighbours" })
      .click();
    await capture("coverage");
    await btn("Track intended contact · i1 ↔ i2").click();
    await idle();
    assert.match(await studio.innerText(), /0 → 5 mm/);
    await studio
      .locator("summary")
      .filter({ hasText: "Unchecked neighbours" })
      .click();
    await btn("Track intended contact · i1 ↔ i3").click();
    await idle();
    assert.equal((await studio.innerText()).match(/0 → 5 mm/g)?.length, 2);
    await capture("contacts");
    await btn("Cancel").click();
    await studio.locator("[data-instance=i3]").click();
    await studio.getByLabel("Z", { exact: true }).fill("1");
    await btn("Preview change").click();
    await btn("Apply revision").click();
    await back();
    if (process.env.MOONMOLD_ASSEMBLY_TRIAL === "1") {
      await page.setViewportSize({ width: 1440, height: 900 });
      await page.locator("#layout-file").setInputFiles(".tmp/console.json");
      await page.locator("#wb-export").click();
      await page.getByRole("button", { name: "Continue in design" }).click();
      await idle();
      assert.equal(await studio.locator("[data-instance]").count(), 16);
      await btn("Inspect").click();
      await btn("Measure & remember").click();
      await btn("Download observation").waitFor();
      await capture("console");
      await back();
      await open(".tmp/aqua.json");
      await capture("aqua");
      await studio.locator("[data-instance=i2]").click();
      const recipe = page.waitForEvent("download");
      await btn("Part recipe").click();
      const partFile = root + "/aqua-part.json";
      await (await recipe).saveAs(partFile);
      await studio.getByLabel("Z", { exact: true }).fill("15.6");
      await btn("Preview change").click();
      await btn("Apply revision").click();
      await btn("Changes").click();
      await capture("changes");
      await back();
      await open(partFile);
      assert.equal(await studio.locator("[data-instance]").count(), 1);
      await back();
      await open(".tmp/t1.request.json");
      await capture("large");
      assert.equal(await studio.locator("[data-instance]").count(), 171);
      const started = performance.now();
      await btn("Load detailed geometry").click();
      // Wait for the native job's own 90 s deadline, then allow UI cleanup.
      await studio
        .locator('.wb-app[aria-busy="false"]')
        .waitFor({ timeout: 95_000 });
      assert.equal(await btn("Load detailed geometry").count(), 0);
      console.log(
        "T1 detailed geometry in Chrome (ms)",
        Math.round(performance.now() - started),
      );
      await btn("Isolate").click();
      await capture("detail");
      await studio.locator("[data-instance=i58]").click();
      assert.match(await studio.innerText(), /i58, i70, i123, i135/);
      await studio
        .getByLabel("Find a parameter")
        .fill("Join 1 · Cylinder · Height");
      await studio
        .locator("summary")
        .filter({ hasText: "Name this dimension" })
        .click();
      await studio.getByLabel("Dimension name").fill("Cylinder height");
      await btn("Preview change").click();
      await btn("Apply revision").click();
      await btn("Cylinder height · mm").waitFor();
      await capture("shared");
    }
    const chinese = await browser.newPage({
      locale: "zh-CN",
      viewport: { width: 390, height: 844 },
    });
    await chinese.goto(page.url());
    await chinese.getByRole("button", { name: "试用装配示例" }).click();
    const zh = chinese.locator("dialog.design");
    await zh.getByRole("button", { name: "预览修改" }).waitFor();
    assert.match(await zh.innerText(), /宽度/);
    await chinese.screenshot({ path: root + "/zh-mobile.png" });
    await zh.locator("[data-instance=i2]").click();
    const clickZh = (name) =>
      zh.getByRole("button", { name, exact: true }).click();
    await clickZh("检查");
    await zh.getByLabel("第二个实例").selectOption("i3");
    await zh.getByLabel("目标", { exact: true }).selectOption("clearance");
    await zh.getByLabel("最小值 · mm").fill("70");
    await clickZh("测量并记录");
    await clickZh("比较达到目标的位移");
    await clickZh("预览 · 两侧平分");
    await zh.getByRole("button", { name: "应用修订" }).waitFor();
    assert.match(await zh.innerText(), /72 → 70 mm/);
    await chinese.screenshot({ path: root + "/zh-compare.png" });
    await clickZh("应用修订");
    await clickZh("变更");
    await zh.locator("summary").filter({ hasText: "在新章节继续" }).click();
    await clickZh("开启新章节");
    await zh.getByRole("button", { name: "章节起点" }).waitFor();
    await chinese.screenshot({ path: root + "/zh-chapter.png" });
    const chapterFile = root + "/chapter.design.json";
    const chapterDownload = chinese.waitForEvent("download");
    await clickZh("保存设计");
    await (await chapterDownload).saveAs(chapterFile);
    await chinese.reload();
    await chinese.locator("#layout-file").setInputFiles(chapterFile);
    await zh.locator("[data-instance=i2]").click();
    await clickZh("检查");
    chinese.on("dialog", (d) => d.accept());
    await zh.getByLabel("目标", { exact: true }).selectOption("range");
    await zh.getByLabel("最小值 · mm").fill("69");
    await zh.getByLabel("最大值 · mm").fill("72");
    await zh.getByLabel("偏好值").fill("71");
    await clickZh("测量并记录");
    await zh.locator('.wb-app[aria-busy="false"]').waitFor();
    await clickZh("变更");
    assert.match(await zh.innerText(), /偏离偏好值 · -1 mm/);
    assert.match(await zh.innerText(), /两侧平分/);
    await chinese.screenshot({ path: root + "/zh-range.png" });
    await chinese.close();
    assert.deepEqual(errors, []);
  } catch (error) {
    console.log((await page.locator("body").innerText()).slice(-1300));
    await page.screenshot({ path: root + "/error.png" });
    throw error;
  }
});
