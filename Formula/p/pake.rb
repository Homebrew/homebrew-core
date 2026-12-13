class Pake < Formula
  desc "Turn any webpage into a desktop app with Rust with ease"
  homepage "https://github.com/tw93/Pake"
  url "https://registry.npmjs.org/pake-cli/-/pake-cli-3.22.0.tgz"
  sha256 "41162902d7e0905836034decee6a5c51642ad5d262ef896a5b8aac57502d2ec2"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "621c83ae0c9b43e02c6642a0bf556b0b089c107f079ffdd8d8ed23dfbbdf19ef"
    sha256 cellar: :any, arm64_golden_gate: "65b704dc4c479395e9e88fff1ee829a69fbca5a9aec938180a4e0ea9d3f9b779"
    sha256 cellar: :any, arm64_tahoe:       "ce94525f1979d18bf67e42bdbbc7b5865543de66b5297e5654d867fa521051ba"
    sha256 cellar: :any, arm64_sequoia:     "4b0cfd7c5bc5f0de3e6136f16a8a451625ae9620b1a636eb56fe3003690fe039"
    sha256 cellar: :any, arm64_linux:       "7528ebe199993a8704b24a15ce448e57d9486fe193d2caa12f5796fa1390afdf"
    sha256 cellar: :any, x86_64_linux:      "7af1aa59370411225c600e6537ac950253579803ef4c8ca08628f8752744f996"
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
    url "https://registry.npmjs.org/node-gyp/-/node-gyp-13.1.0.tgz"
    sha256 "15663ca4944844139023390f057e86f1897d855959ea7e96f151d4873be8c71f"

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
