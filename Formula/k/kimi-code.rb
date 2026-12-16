class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.10.1.tgz"
  sha256 "ad75ded64dd595c6fa35ce6db3c2cccd2f43abf10ce34860d13971817b27fe90"
  license "MIT"

  bottle do
    manifest_sha256 "d6984aebf8aab82934bb0b474961e7fbf767c78b84fe2a0e5e31982575edf206"
    sha256 cellar: :any, arm64_golden_gate: "8dbf725f2c68e54f12dbcb80137e5c2ceca1bc1841c8604b4aa698c5ccc6d51f"
    sha256 cellar: :any, arm64_tahoe:       "8dbf725f2c68e54f12dbcb80137e5c2ceca1bc1841c8604b4aa698c5ccc6d51f"
    sha256 cellar: :any, arm64_sequoia:     "8dbf725f2c68e54f12dbcb80137e5c2ceca1bc1841c8604b4aa698c5ccc6d51f"
    sha256 cellar: :any, arm64_linux:       "df0f8308510695afcd4fa8604043c64b1c72437fbc9a4fca9b209d33994772f9"
    sha256 cellar: :any, x86_64_linux:      "eb23febde259c22b2805b109705b314d06bee4b7564ffe1045ea62a2d834d370"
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
