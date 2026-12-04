class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.9.0.tgz"
  sha256 "4eadf08c00233defad8b36b2abc0cc7f22fec1a6e6ffb738a1f91b99798ff213"
  license "MIT"

  bottle do
    manifest_sha256 "449ff10a2f419fed62eec3373a4e969be661819e3b6ff0bb1fce752c84c9e51d"
    sha256 cellar: :any, arm64_golden_gate: "bc0ac9c0ee4a43e6bb3c04ac585b502bc6e48a277bd817ef269c3cbecdfc2440"
    sha256 cellar: :any, arm64_tahoe:       "bc0ac9c0ee4a43e6bb3c04ac585b502bc6e48a277bd817ef269c3cbecdfc2440"
    sha256 cellar: :any, arm64_sequoia:     "bc0ac9c0ee4a43e6bb3c04ac585b502bc6e48a277bd817ef269c3cbecdfc2440"
    sha256 cellar: :any, arm64_linux:       "b0bc1e922fcefe0f636f57085c07afdc34e925883667cc76b2260e58d0cbfefb"
    sha256 cellar: :any, x86_64_linux:      "b947c03752dd29cdb456f22b7c647820d50bda7f98115f432da46cbc02f5dc4e"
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
