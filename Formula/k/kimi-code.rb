class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.11.0.tgz"
  sha256 "df597cbeddaea3a1b4ee370ddb2f5ac0b903d5ec419e93cc8259a7910a27437d"
  license "MIT"

  bottle do
    manifest_sha256 "02cf8f22a9bc3a8ad2151d17eda50bad436442267d8d9847eb26c6b296e65003"
    sha256 cellar: :any, arm64_golden_gate: "b230862e57ef48b625d36519702da6b7197cf8968195138a9449c360b7d83eee"
    sha256 cellar: :any, arm64_tahoe:       "b230862e57ef48b625d36519702da6b7197cf8968195138a9449c360b7d83eee"
    sha256 cellar: :any, arm64_sequoia:     "b230862e57ef48b625d36519702da6b7197cf8968195138a9449c360b7d83eee"
    sha256 cellar: :any, arm64_linux:       "12147acb0c51c4f6a4519c1897a0fe82912fcbdfb25d53b5ff5aeff3d0d532af"
    sha256 cellar: :any, x86_64_linux:      "6bfa04ac590c8abcffd51537a2555babcb6840bcc6dfe00de90ec4ba4cd70fdd"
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
