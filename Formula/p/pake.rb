class Pake < Formula
  desc "Turn any webpage into a desktop app with Rust with ease"
  homepage "https://github.com/tw93/Pake"
  url "https://registry.npmjs.org/pake-cli/-/pake-cli-3.23.0.tgz"
  sha256 "1979e4947e7405c3b8fabc2db80800e6b0ebb4533093efb10a54607aa0a0ab54"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "8580227f52e6d41aa3577afb9c3f792144a3d04185af0ad16b41711e5f15efba"
    sha256 cellar: :any, arm64_golden_gate: "b8ddaaab55b4d2a0ca344534ce378d4a4145778a25c55482371462e2ac9f4e73"
    sha256 cellar: :any, arm64_tahoe:       "26ec7eaa781340cbe3eae2f791ead999ec9599b3f4af10a88347079f54b255c8"
    sha256 cellar: :any, arm64_sequoia:     "db45c5a26f9fc965c080aaf6968817710b57f70fe57372fc113c1f3c9c50bc33"
    sha256 cellar: :any, arm64_linux:       "b64990cbf61cce8dce4f12cb032c3afb740c2bc6c24e398398176876aa36f8ab"
    sha256 cellar: :any, x86_64_linux:      "d20c600d37e4b361737250089443cc9a374db776df0a237604eb10bf2f7ac975"
  end

  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "node"
  depends_on "pnpm"
  depends_on "rust"
  depends_on "vips"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "patchelf" => :build
    depends_on "xz"
  end

  # Resources needed to build sharp from source to avoid bundled vips
  # https://sharp.pixelplumbing.com/install/#building-from-source
  resource "node-addon-api" do
    url "https://registry.npmjs.org/node-addon-api/-/node-addon-api-8.9.2.tgz"
    sha256 "4cd65698541b19a33f798f1dc25c02c6ed1c9d7749b8824b1a1ccecdd197c8ea"

    livecheck do
      url :url
    end
  end

  resource "node-gyp" do
    url "https://registry.npmjs.org/node-gyp/-/node-gyp-13.2.0.tgz"
    sha256 "737c31b6a9f3ec5e422af22790e159d80ea5be91f2b199ed632c3dafc8b9885b"

    livecheck do
      url :url
    end
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args, *resources.map(&:cached_download)
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/pake-cli/node_modules"
    libexec.glob("#{node_modules}/.pnpm/fsevents@*/node_modules/fsevents/fsevents.node").each do |f|
      deuniversalize_machos f
    end

    # Help the prebuilt `@tauri-apps/cli` module find Homebrew's `liblzma`.
    if OS.linux?
      node_modules.glob("@tauri-apps/cli-linux-*/cli.linux-*.node").each do |f|
        system "patchelf", "--set-rpath", formula_opt_lib("xz"), f
      end
    end

    ENV["SHARP_FORCE_GLOBAL_LIBVIPS"] = "1"

    # `sharp` ships prebuilds whose bundled `vips` shares the brewed soname
    rm_r(node_modules.glob("@img/sharp-*/lib/*.node"))
    rm_r(node_modules.glob("@img/sharp-libvips-*/lib/libvips-cpp.*"))
    cd node_modules/"sharp" do
      system "npm", "run", "build"
      rm_r("src/build/Release/obj.target")
    end
  end

  test do
    require "expect"
    assert_match version.to_s, shell_output("#{bin}/pake --version")

    (testpath/"index.html").write <<~HTML
      <h1>Hello, World!</h1>
    HTML

    # `brew test` runs with the keg read-only, but Pake creates its build cache
    # lock in Cargo's target directory before it does anything else.
    ENV["CARGO_TARGET_DIR"] = testpath/"target"

    begin
      io = IO.popen("#{bin}/pake index.html --use-local-file --iterative-build --name test")
      sleep 5
    ensure
      Process.kill("TERM", io.pid)
      Process.wait(io.pid)
    end

    assert_match "No icon provided, using default icon.", io.read
  end
end
