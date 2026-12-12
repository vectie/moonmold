// Optional real-browser journey. Playwright is needed only for this test.
import test from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { mkdir, mkdtemp, readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { createOperatorServer } from "../adapter/operator-server.mjs";
const { chromium } = createRequire(import.meta.url)("playwright");

test("balance, constrained alternatives and historical reruns in desktop and mobile Chrome", async (t) => {
  await mkdir(resolve(".tmp"), { recursive: true });
  const root = await mkdtemp(resolve(".tmp/relations-browser-"));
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
    const summary = (name) =>
      studio.locator("summary", { hasText: name }).click();
    await studio.locator("[data-instance=i2]").click();
    await btn("Inspect").click();
    await studio.getByLabel("Second instance").selectOption("i3");
    await studio.getByLabel("Purpose", { exact: true }).selectOption("range");
    await studio.getByLabel("Minimum · mm").fill("70");
    await studio.getByLabel("Maximum · mm").fill("73");
    await studio.getByLabel("Preferred · mm").fill("70");
    await btn("Measure & remember").click();
    await summary("Compare side gaps");
    await studio.getByLabel("Middle instance").selectOption("i4");
    await btn("Track balance").click();
    await idle();
    assert.match(await studio.innerText(), /6 \/ 6 mm/);
    await summary("Edit or recheck balance");
    await studio.getByLabel("Balance goal").last().selectOption("exact");
    await btn("Save & check all three pairs").click();
    await idle();
    const calculate = async () => {
      await summary("Find feasible spans");
      await studio.getByLabel("Support shift").fill("0.25");
      await btn("Calculate spans").click();
    };
    await calculate();
    assert.match(await studio.innerText(), /Even if centered/);
    await btn("Undo").click();
    await idle();
    await calculate();
    assert.match(await studio.innerText(), /70.5 – 72.5 mm/);
    await capture("interval");
    await btn("Compare feasible moves").click();
    const first = "Preview · Nearest preference · 70.5 mm";
    await btn(first).waitFor();
    assert.match(await studio.innerText(), /Worst span margin 1 mm/);
    await studio.getByLabel("Reason for choice").fill("Closest allowed span");
    await capture("comparison");
    await btn(first).click();
    await btn("Original bounds").click();
    assert.match(
      await studio.innerText(),
      /Nominal margin 0.5 mm · Worst trial 0 mm/,
    );
    assert.ok((await studio.locator("path.ghost").count()) > 0);
    await page.keyboard.down("b");
    assert.equal(await btn("Before").getAttribute("aria-pressed"), "true");
    await page.keyboard.up("b");
    assert.equal(
      await btn("Original bounds").getAttribute("aria-pressed"),
      "true",
    );
    const pair = studio.locator(".d-locate").first();
    await pair.click();
    assert.equal(await pair.getAttribute("aria-pressed"), "true");
    await pair.click();
    await btn("Back to options").click();
    assert.equal(
      await studio.getByLabel("Reason for choice").inputValue(),
      "Closest allowed span",
    );
    await btn(first).click();
    await btn("Apply revision").click();
    await btn("Changes").click();
    await summary("Continue in a new chapter");
    await btn("Start chapter").click();
    await idle();
    const file = root + "/continued.design.json";
    const download = page.waitForEvent("download");
    await btn("Save design").click();
    await (await download).saveAs(file);
    await back();
    await page.reload();
    await open(file);
    await btn("Changes").click();
    await summary("Closest allowed span");
    await studio.getByLabel("Rerun motion").selectOption("linked");
    await btn("Rerun on current design").click();
    assert.match(await studio.innerText(), /Worst span margin 0.5 mm/);
    await capture("rerun");
    const mobile = await browser.newPage({
      locale: "zh-CN",
      viewport: { width: 390, height: 844 },
    });
    mobile.on("pageerror", (e) => errors.push(e.message));
    await mobile.goto(page.url());
    await mobile.locator("#layout-file").setInputFiles(file);
    const zh = mobile.locator("dialog.design");
    await zh.getByRole("button", { name: "检查", exact: true }).click();
    await zh.locator("summary", { hasText: "查找可行跨度" }).click();
    await zh.getByLabel("支撑偏移").fill("0.25");
    await zh.getByRole("button", { name: "计算跨度" }).click();
    await zh.getByRole("button", { name: "比较可行位移" }).click();
    await zh.getByRole("button", { name: /预览 · 最大跨度余量/ }).waitFor();
    assert.match(await zh.innerText(), /固定 i4/);
    assert.ok(
      await zh
        .locator(".wb-inspector")
        .evaluate((el) => el.scrollWidth <= el.clientWidth),
    );
    await mobile.screenshot({ path: root + "/zh-comparison.png" });
    await zh.getByRole("button", { name: /预览 · 最大跨度余量/ }).click();
    const apply = zh.getByRole("button", { name: "应用修订" });
    await apply.waitFor();
    const rect = await apply.boundingBox();
    assert.ok(rect.y + rect.height <= 844);
    assert.ok((await zh.locator("canvas").boundingBox()).height >= 240);
    assert.ok((await zh.locator(".wb-inspector").boundingBox()).height >= 110);
    await zh.getByRole("button", { name: "展开详情" }).click();
    assert.ok((await zh.locator(".wb-inspector").boundingBox()).height >= 600);
    await zh.getByRole("button", { name: "返回画布" }).click();
    await zh.getByRole("button", { name: "保留原版" }).click();
    assert.equal(await apply.count(), 0);
    assert.deepEqual(errors, []);
  } catch (e) {
    console.log((await studio.innerText()).slice(-1100));
    await page.screenshot({ path: root + "/failure.png" });
    throw e;
  }
});
