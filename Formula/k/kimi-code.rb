class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.12.0.tgz"
  sha256 "fbe99ca4097f0559e803e1b8d8a2ce302a4d2a221285e804f26e3d9bc988ffb7"
  license "MIT"

  bottle do
    manifest_sha256 "c3f7bc22c82ebc87068a94ce09420c5c849841547d798436f8b174e02d100171"
    sha256 cellar: :any, arm64_golden_gate: "3869128fa6c26aa6b299bf48ad540e360ddc16d76b7990b181ac0fa34fb52582"
    sha256 cellar: :any, arm64_tahoe:       "3869128fa6c26aa6b299bf48ad540e360ddc16d76b7990b181ac0fa34fb52582"
    sha256 cellar: :any, arm64_sequoia:     "3869128fa6c26aa6b299bf48ad540e360ddc16d76b7990b181ac0fa34fb52582"
    sha256 cellar: :any, arm64_linux:       "a0f271773e8797dcf54df52bcc31c3ebf6888eb092b5e38a66319f411594e6a8"
    sha256 cellar: :any, x86_64_linux:      "0e37cd278ae66b7ac2aa959eed68d30d094aaada6e075b866c44b4ed5cec3975"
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
