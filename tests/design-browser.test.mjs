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
  const idle = () => studio.locator('.wb-app[aria-busy="false"]').waitFor();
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
      await btn("Load detailed geometry").click();
      await idle();
      await btn("Isolate").click();
      await capture("detail");
      assert.equal(await btn("Load detailed geometry").count(), 0);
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
    await chinese.close();
    assert.deepEqual(errors, []);
  } catch (error) {
    console.log((await page.locator("body").innerText()).slice(-1300));
    await page.screenshot({ path: root + "/error.png" });
    throw error;
  }
});
