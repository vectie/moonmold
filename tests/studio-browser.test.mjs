// Optional real-browser journey. Playwright is needed only for this test.
import test from "node:test";
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import { mkdir, mkdtemp, readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { createOperatorServer } from "../adapter/operator-server.mjs";
const { chromium } = createRequire(import.meta.url)("playwright");

test("blank scene, on-canvas grips, numeric dimensions, reversible edits and touch", async (t) => {
  await mkdir(resolve(".tmp"), { recursive: true });
  const root = await mkdtemp(resolve(".tmp/authoring-"));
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

  const requests = [];
  page.on("pageerror", (e) => errors.push(e.message));
  page.on("request", (r) => {
    if (r.url().endsWith("/api/design/native")) requests.push(r.url());
  });
  page.on("dialog", (d) => d.accept());
  const studio = page.locator("dialog.design");
  const btn = (name) => studio.getByRole("button", { name, exact: true });
  const field = (name) => studio.getByLabel(name, { exact: true });
  const idle = () =>
    studio.locator("[aria-busy=false]").waitFor({ timeout: 125000 });
  const click = async (name) => {
    await btn(name).click();
    await idle();
  };
  const shot = async (name) => {
    await page.waitForTimeout(150);
    await page.screenshot({ path: root + "/" + name + ".png" });
  };
  const canvas = studio.locator("canvas");
  const drag = async (x, y, x2, y2) => {
    await page.mouse.move(x, y);
    await page.mouse.down();
    await page.mouse.move(x2, y2, { steps: 10 });
    await page.mouse.up();
  };
  const grip = async (label, dx, dy) => {
    const p = await btn(label).boundingBox();
    const x = p.x + p.width / 2,
      y = p.y + p.height / 2;
    await drag(x, y, x + dx, y + dy);
  };
  const url = "http://127.0.0.1:" + server.address().port;
  page.setDefaultTimeout(8500);
  try {
    await page.goto(url);
    await page.locator("#wb-new-box").click();
    await idle();
    await shot("workplane");
    const r = await canvas.boundingBox();
    await drag(r.x + 135, r.y + 250, r.x + 460, r.y + 340);
    assert.notEqual(await field("Width").inputValue(), "100");
    await field("Width").fill("100");
    await field("Depth").fill("60");
    await field("Height").fill("5");
    for (const k of ["X", "Y", "Z"]) await field(k).fill("0");
    assert.equal(requests.length, 0);
    await click("Finish");
    assert.equal(requests.length, 1);
    assert.match(await studio.innerText(), /30000 mm/);
    await btn("Resize +Z").click();
    assert.equal(await field("Height").inputValue(), "5");
    await field("Height").fill("6");
    await field("Height").press("Enter");
    await idle();
    assert.match(await studio.innerText(), /36000 mm/);
    await click("Undo");
    await click("Undo");
    assert.equal(await studio.locator("[data-instance]").count(), 0);
    await click("Redo");
    await click("Redo");
    const count = requests.length;
    await grip("Resize +Z", 0, -50);
    assert.ok(Number(await field("Height").inputValue()) > 6);
    await shot("pull");
    assert.equal(requests.length, count);
    await page.keyboard.press("Escape");
    await idle();
    assert.equal(await studio.locator("[data-instance]").count(), 1);
    await click("Resize");
    await btn("Resize −X").click();
    await field("Width").fill("110");
    assert.equal(await field("X").inputValue(), "-10");
    await click("Cancel");
    await click("Duplicate");
    await field("X").fill("110");
    await click("Finish");
    assert.equal(await studio.locator("[data-instance]").count(), 2);
    await click("Move");
    await grip("Move X", 20, 5);
    assert.notEqual(await field("X").inputValue(), "110");
    await click("Cancel");
    await click("Top");
    await page.waitForTimeout(150);
    const area = await canvas.boundingBox();
    await page.mouse.click(
      area.x + area.width * 0.39,
      area.y + area.height * 0.5,
    );
    await studio.locator("[data-instance=i1][aria-pressed=true]").waitFor();
    await click("Measure");
    await page.mouse.click(
      area.x + area.width * 0.39,
      area.y + area.height * 0.5,
    );
    await page.mouse.click(
      area.x + area.width * 0.61,
      area.y + area.height * 0.5,
    );
    await click("Measure & remember");
    await btn("Download observation").waitFor();
    assert.match(await studio.innerText(), /10 mm/);
    await click("Edit");
    await click("Delete");
    assert.match(await studio.innerText(), /unresolved/);
    await click("Delete object");
    await click("Review");
    assert.match(await studio.innerText(), /Unresolved after deletion/);
    await click("Undo");
    await click("Model");
    await click("Cylinder");
    await field("Diameter").fill("12");
    await field("Height").fill("30");
    await field("X").fill("105");
    await click("Finish");
    assert.match(await studio.innerText(), /Unchecked neighbours/);
    await studio
      .locator("summary", { hasText: "Unchecked neighbours" })
      .click();
    await studio
      .getByRole("button", { name: /Track intended contact/ })
      .first()
      .click();
    await idle();
    await studio.locator(".d-locate").first().waitFor();
    await click("Apply revision");
    await click("Isometric");
    await shot("objects");
    const download = page.waitForEvent("download");
    await btn("Save design").click();
    const file = root + "/solid.design.json";
    await (await download).saveAs(file);
    const log = JSON.parse(await readFile(file, "utf8"));
    assert.equal(log.schema, "moonmold.editable-design.v5");
    assert.equal(log.construction_release, false);
    await btn("Back").click();
    await page.locator("#layout-file").setInputFiles(file);
    await idle();
    assert.equal(await studio.locator("[data-instance]").count(), 3);
    assert.match(await studio.innerText(), /Changes from original/);
    await click("Model");
    await btn("Resize +Z").waitFor();
    const mobile = await browser.newPage({
      hasTouch: true,
      locale: "zh-CN",
      viewport: { width: 390, height: 844 },
    });
    mobile.on("pageerror", (e) => errors.push(e.message));
    await mobile.goto(url);
    await mobile.locator("#wb-new-cylinder").tap();
    const dialog = mobile.locator("dialog.design");
    const rect = await dialog.locator("canvas").boundingBox();
    const session = await mobile.context().newCDPSession(mobile);
    const touch = (type, points) =>
      session.send("Input.dispatchTouchEvent", {
        type,
        touchPoints: points.map(([x, y], id) => ({
          x: x + rect.x,
          y: y + rect.y,
          id,
        })),
      });
    await touch("touchStart", [
      [100, 100],
      [200, 100],
    ]);
    await touch("touchMove", [
      [80, 100],
      [220, 100],
    ]);
    await touch("touchEnd", []);
    assert.equal(
      await dialog.getByLabel("直径", { exact: true }).inputValue(),
      "40",
    );
    await mobile.touchscreen.tap(rect.x + 100, rect.y + 110);
    await mobile.touchscreen.tap(rect.x + 160, rect.y + 142);
    await dialog.getByLabel("直径", { exact: true }).fill("25");
    await mobile.screenshot({ path: root + "/touch.png" });
    await dialog.getByRole("button", { name: "完成", exact: true }).tap();
    await dialog.locator("[data-instance=i1]").waitFor();
    assert.ok(await dialog.evaluate((el) => el.scrollWidth <= el.clientWidth));
    assert.deepEqual(errors, []);
  } catch (err) {
    console.log(errors, (await studio.innerText()).slice(-650));
    await shot("error");
    throw err;
  }
});
