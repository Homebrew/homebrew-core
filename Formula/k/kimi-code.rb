class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.10.2.tgz"
  sha256 "700165bd75c38c446584e496ab9aa0ed122e92d7dcfdd72ed255a30c0d2f1828"
  license "MIT"

  bottle do
    manifest_sha256 "590d9f2d40766e3f1cc817ce222175fa23fd522c4b9b89f239163c71db243335"
    sha256 cellar: :any, arm64_golden_gate: "26e785f73bc9429964828fb52bcc291e72147982140b94dc3740f6d4f6f80b2b"
    sha256 cellar: :any, arm64_tahoe:       "26e785f73bc9429964828fb52bcc291e72147982140b94dc3740f6d4f6f80b2b"
    sha256 cellar: :any, arm64_sequoia:     "26e785f73bc9429964828fb52bcc291e72147982140b94dc3740f6d4f6f80b2b"
    sha256 cellar: :any, arm64_linux:       "17738431d6927ca93888c9602900e66cbe255ba6196500742ade5587e2b92f4f"
    sha256 cellar: :any, x86_64_linux:      "184c0c4b5c2943f9d060e7637bc826ecc9c345833c64de83593724ebf87fc55e"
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
