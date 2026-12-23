class XcodeKotlin < Formula
  desc "Kotlin Native Xcode Plugin"
  homepage "https://touchlab.co/xcodekotlin"
  url "https://github.com/touchlab/xcode-kotlin/archive/refs/tags/2.2.3.tar.gz"
  sha256 "c9c778592b625ab6212030337bb86d4905d1331fe9f1b1e8c434a62824d3e224"
  license "Apache-2.0"
  head "https://github.com/touchlab/xcode-kotlin.git", branch: "main"

  bottle do
    manifest_sha256 "9af0757e1ef7aff5952f64d9e48d953c2d2b930664b125ca4b7e1f22e62094da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "09032141a0dc3cfcd3da285bc05945b206d174f95195fdb7f19ef7d5c9df517e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3c03de5bf8ec691267753af2169d1bc0d205a19a6de44e6ab4500ab9e05a923e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2e8eba270272f85bdc7be137f8ad9ad903ceb6ceab7f50f6cfcf8fc398709d9"
  end

  depends_on "gradle" => :build
  depends_on xcode: ["12.5", :build]
  depends_on :macos

  allow_network_access! :build

  def install
    suffix = Hardware::CPU.intel? ? "X64" : "Arm64"
    system "gradle", "--no-daemon", "linkReleaseExecutableMacos#{suffix}", "preparePlugin"
    bin.install "build/bin/macos#{suffix}/releaseExecutable/xcode-kotlin.kexe" => "xcode-kotlin"
    share.install Dir["build/share/*"]
  end

  test do
    output = shell_output("#{bin}/xcode-kotlin info --only")
    assert_match(/Bundled plugin version:\s*#{version}/, output)
    assert_match(/Installed plugin version:\s*(?:(?:\d+)\.(?:\d+)\.(?:\d+)|none)/, output)
    assert_match(/Language spec installed:\s*(?:Yes|No)/, output)
    assert_match(/LLDB init installed:\s*(?:Yes|No)/, output)
    assert_match(/LLDB Xcode init sources main LLDB init:\s*(?:Yes|No)/, output)
  end
end
