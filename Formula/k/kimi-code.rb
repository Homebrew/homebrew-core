class KimiCode < Formula
  desc "AI coding agent for your terminal"
  homepage "https://moonshotai.github.io/kimi-code/"
  url "https://registry.npmjs.org/@moonshot-ai/kimi-code/-/kimi-code-2.10.0.tgz"
  sha256 "aed98f6f2c12c0bda46e7727c430b43835c585dde312e8058a12a5d2eb9a1710"
  license "MIT"

  bottle do
    manifest_sha256 "e8965760431b3e6086c7afe8a79d8efff85aa783de01cd3174cddd9ed828388a"
    sha256 cellar: :any, arm64_golden_gate: "1c8da8e59962f702f38c7f3da0be4db6b516c346c97297db981e2c18b35006ee"
    sha256 cellar: :any, arm64_tahoe:       "1c8da8e59962f702f38c7f3da0be4db6b516c346c97297db981e2c18b35006ee"
    sha256 cellar: :any, arm64_sequoia:     "1c8da8e59962f702f38c7f3da0be4db6b516c346c97297db981e2c18b35006ee"
    sha256 cellar: :any, arm64_linux:       "0c8d98a64388549f662effb9112cea93e56c5e4546d47cfda61039f9908c6fe1"
    sha256 cellar: :any, x86_64_linux:      "647469dfeae1a9a5e68382539461730a969ee79a7f51a26d9eb283e39ca6db75"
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
