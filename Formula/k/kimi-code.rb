class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.10.0.tgz"
  sha256 "aed98f6f2c12c0bda46e7727c430b43835c585dde312e8058a12a5d2eb9a1710"
  license "MIT"

  bottle do
    manifest_sha256 "6b4d1cdd8c81f6bf524a55aa69c54d5116c81007db727552aaa7c8c6edceb051"
    sha256 cellar: :any, arm64_golden_gate: "5108eade6156594dd1f8f72825c43ab3f2626a9d4789e7a374a9a47a5d80f1ee"
    sha256 cellar: :any, arm64_tahoe:       "5108eade6156594dd1f8f72825c43ab3f2626a9d4789e7a374a9a47a5d80f1ee"
    sha256 cellar: :any, arm64_sequoia:     "5108eade6156594dd1f8f72825c43ab3f2626a9d4789e7a374a9a47a5d80f1ee"
    sha256 cellar: :any, arm64_linux:       "1dd989e514cdd5baac6102d26f46bffadc78b2bbbce325399c7021f9dddaae27"
    sha256 cellar: :any, x86_64_linux:      "6446f68b2a18beb969b7076d5900ab935400a2d65033c88ca9f76dd2b4dfbc87"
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
