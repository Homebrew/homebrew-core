class OpenScienceCli < Formula
  desc "AI research workbench for reproducible science"
  homepage "https://github.com/aipoch/open-science"
  url "https://github.com/aipoch/open-science/archive/refs/tags/v1.4.2.tar.gz"
  sha256 "d35de65bc2c0f91add05bcb7ca1561c03f2190b6ccffdf03c167120d3d16083b"
  license "Apache-2.0"

  depends_on "pkgconf" => :build
  depends_on "python@3.15" => :build
  depends_on "glib"
  depends_on "micromamba"
  depends_on "node"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "rust" => :build
    depends_on "dbus"
    depends_on "libsecret"
    depends_on "openssl@3"
    depends_on "zlib-ng-compat"

    resource "prisma-engines" do
      url "https://github.com/prisma/prisma-engines/archive/c2990dca591cba766e3b7ef5d9e8a84796e47ab7.tar.gz"
      version "c2990dca591cba766e3b7ef5d9e8a84796e47ab7"
      sha256 "588e7a91d67996daf75009a6f684685045d8579eeff1841b8b0aa0c640556708"
    end
  end

  # Sharp requires these headers when building against Homebrew vips.
  resource "node-addon-api" do
    url "https://registry.npmjs.org/node-addon-api/-/node-addon-api-8.9.2.tgz"
    sha256 "4cd65698541b19a33f798f1dc25c02c6ed1c9d7749b8824b1a1ccecdd197c8ea"
  end

  # The backend integration test listens on localhost.
  allow_network_access! :test

  def fetch
    system "npm", "ci", *std_npm_args(prefix: false)
    system "node", "node_modules/prisma/build/index.js", "generate"
    return unless OS.linux?

    resource("prisma-engines").stage buildpath/"prisma-engines"
    cd "prisma-engines" do
      # metrics 0.23.1 fixes the recorder lifetime error on current Rust.
      inreplace "Cargo.lock" do |s|
        s.sub! "name = \"metrics\"\nversion = \"0.23.0\"", "name = \"metrics\"\nversion = \"0.23.1\""
        s.sub! "884adb57038347dfbaf2d5065887b6cf4312330dc8e94bc30a1a839bd79d3261",
               "3045b4193fbdc5b5681f32f11070da9be3609f189a79f3390706d42587f46bb5"
      end
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    ENV["npm_config_offline"] = "true"
    ENV["npm_config_nodedir"] = formula_opt_prefix("node")
    ENV["PYTHON"] = formula_opt_bin("python@3.15")/"python3.15"
    ENV["SHARP_FORCE_GLOBAL_LIBVIPS"] = "1"

    (buildpath/"node_modules/node-addon-api").install resource("node-addon-api")
    system "node", "node_modules/patch-package/index.js", "--error-on-fail"
    rm_r(buildpath.glob("node_modules/@img/sharp-*"))
    cd "node_modules/sharp" do
      system "npm", "run", "build"
      rm_r((Pathname.pwd/"src/build/Release").children.reject { |path| path.extname == ".node" })
    end

    platform = OS.mac? ? "mac" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"
    (buildpath/"resources/bin"/platform/arch).mkpath
    ln_s formula_opt_bin("micromamba")/"micromamba", buildpath/"resources/bin"/platform/arch/"micromamba"
    ENV["OPEN_SCIENCE_BUILD_NATIVE_FROM_SOURCE"] = "1"
    if OS.linux?
      cd "prisma-engines" do
        ENV["GIT_HASH"] = resource("prisma-engines").version.to_s
        ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@3")
        ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin"
        system "cargo", "rustc", "--release", "--frozen", "--package", "query-engine-node-api",
               "--", "-C", "link-arg=-Wl,-rpath,#{formula_opt_lib("openssl@3")}"
        cp "target/release/libquery_engine.so", buildpath/"libquery_engine.node"
      end
      ENV["PRISMA_QUERY_ENGINE_LIBRARY"] = buildpath/"libquery_engine.node"
    end
    system "npm", "run", "stage:backend"
    libexec.install (buildpath/"out/standalone").children

    if OS.linux?
      # Homebrew uses glibc; the optional musl Canvas binary is not loadable here.
      rm_r libexec/"node_modules/@napi-rs/canvas-linux-#{arch}-musl"
    end
    chmod 0755, libexec/"cli.mjs"
    bin.install_symlink libexec/"cli.mjs" => "open-science"
  end

  test do
    ENV["OPEN_SCIENCE_CONFIG_ROOT"] = testpath/"profile"
    ENV["OPEN_SCIENCE_WEB_PORT"] = "0"
    assert_equal version.to_s, shell_output("#{bin}/open-science --version").strip
    initialized = JSON.parse(shell_output("#{bin}/open-science init --json"))
    assert_equal (testpath/"profile").to_s, initialized.fetch("configRoot")
    assert_equal false, JSON.parse(shell_output("#{bin}/open-science status --json", 1)).fetch("running")

    (testpath/"native.cjs").write <<~JS
      const assert = require('node:assert/strict');
      const { createRequire } = require('node:module');
      const requireInstalled = createRequire('#{libexec}/package.json');
      const { PrismaClient } = requireInstalled('@prisma/client');
      const { createCanvas } = requireInstalled('@napi-rs/canvas');
      const sharp = requireInstalled('sharp');
      requireInstalled('@aipoch/process-tree-native');
      requireInstalled('@aipoch/safe-file-publisher-native');
      (async () => {
        const db = new PrismaClient({datasources: {db: {url: 'file:#{testpath}/test.db'}}});
        try {
          const result = await db.$queryRawUnsafe('SELECT 42 AS answer');
          assert.equal(Number(result[0].answer), 42);
        } finally {
          await db.$disconnect();
        }
        const canvas = createCanvas(16, 16);
        canvas.getContext('2d').fillRect(0, 0, 16, 16);
        const image = await sharp(canvas.toBuffer('image/png')).resize(8, 8).png().toBuffer();
        const metadata = await sharp(image).metadata();
        assert.equal(metadata.width, 8);
        assert.equal(metadata.height, 8);
      })().catch(error => { console.error(error); process.exitCode = 1; });
    JS
    system formula_opt_bin("node")/"node", testpath/"native.cjs"

    require "utils/linkage"
    sharp = libexec.glob("node_modules/sharp/src/build/Release/sharp-*.node").first
    libvips = formula_opt_lib("vips")/shared_library("libvips")
    assert sharp && Utils.binary_linked_to_library?(sharp, libvips), "Sharp must link to Homebrew vips"

    return unless OS.linux?

    begin
      system bin/"open-science", "start", "--no-open", "--credential-store=file"
      project = JSON.parse(shell_output("#{bin}/open-science project create 'Homebrew test' --json"))
      assert_equal "Homebrew test", project.fetch("name")
    ensure
      system bin/"open-science", "stop"
    end
  end
end
