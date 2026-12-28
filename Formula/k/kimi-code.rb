class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.11.1.tgz"
  sha256 "7ca2bb7e694a01565705215dbc473837dd879780d4d78899f2d61f5e59045465"
  license "MIT"

  bottle do
    manifest_sha256 "9a906b1e648f455e71ca4dc8411c982187dcb28d3a176e38c83cc9b5482abc58"
    sha256 cellar: :any, arm64_golden_gate: "b567cdecd72f80e3fb0b11ba2dcf51f47f3a5d6c6778ff8e7deb23493b28df42"
    sha256 cellar: :any, arm64_tahoe:       "b567cdecd72f80e3fb0b11ba2dcf51f47f3a5d6c6778ff8e7deb23493b28df42"
    sha256 cellar: :any, arm64_sequoia:     "b567cdecd72f80e3fb0b11ba2dcf51f47f3a5d6c6778ff8e7deb23493b28df42"
    sha256 cellar: :any, arm64_linux:       "913174e26b652b985f2da1b01f3bf40f42c96dfa9975471c520429f7e04e5248"
    sha256 cellar: :any, x86_64_linux:      "16c1e141503b46eaabc553a9ff78bd3912bc922e01733a899a4863f32d017b5a"
  end

  depends_on "node"

  on_linux do
    depends_on "patchelf" => :build
    depends_on "libxcb"
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir[libexec/"bin/*"]

    kimi_code_prefix = libexec/"lib/node_modules/@moonshot-ai/kimi-code"
    node_modules = kimi_code_prefix/"node_modules"

    # Remove non-native architecture binaries from `native`
    other_arch = Hardware::CPU.arm? ? "x64" : "arm64"
    os = OS.kernel_name.downcase
    rm_r kimi_code_prefix/"native/#{os}/prebuilds/#{os}-#{other_arch}"

    if OS.mac?
      # Strip universal binary to native architecture for `clipboard`
      deuniversalize_machos "#{node_modules}/@mariozechner/clipboard-darwin-universal/clipboard.darwin-universal.node"
    else
      # Help the bundled native module find Homebrew's libxcb.
      Dir[kimi_code_prefix/"native/linux/prebuilds/*/*.node"].each do |native_module|
        system "patchelf", "--set-rpath", formula_opt_lib("libxcb"), native_module
      end
    end
  end

  test do
    # Chokidar's `fs.watch` crashes without FSEvents access in the macOS sandbox
    ENV["CHOKIDAR_USEPOLLING"] = "1" if OS.mac?

    assert_match version.to_s, shell_output("#{bin}/kimi --version")
    assert_match "No providers configured", shell_output("#{bin}/kimi provider list")
    assert_match "No model configured", shell_output("#{bin}/kimi --prompt hello 2>&1", 1)
  end
end
