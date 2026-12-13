class Sleepytoken < Formula
  desc "Schedule overnight tasks for AI coding agents"
  homepage "https://github.com/erkamyaman/sleepytoken"
  url "https://github.com/erkamyaman/sleepytoken/archive/refs/tags/v1.0.4.tar.gz"
  sha256 "40e7d894f898202a9d5b17a0b7989c7339f063ebf58450450489a12e28cafb7e"
  license "MIT"
  head "https://github.com/erkamyaman/sleepytoken.git", branch: "main"

  bottle do
    manifest_sha256 "0b1d7a5b6015f3538851d45adc9fafaadfc59e1ee72902895f9dc7e0432c01da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bc3b1c2117f94260abcd10c3ac2ed2a3571e4bea38faafc8c900e13cd1752cf9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f356900a79445d9ee60b5691d69f93035f9222e5fe73ad83181649c2dfe431b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "798231ca32f545c302d49b252c7e264c41b1794dbe5e803baa7c82f86b68de9e"
    sha256 cellar: :any,                 arm64_linux:       "28b19fc67a9821f5329fc1c6b728df627833c3f7eff125052746e7718368a944"
    sha256 cellar: :any,                 x86_64_linux:      "a45fdc095e522dc002c28735d729dac2c6baa3449c35ba801a4ab8deeeddde77"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sleepytoken --version")

    ENV["SLEEPYTOKEN_HOME"] = testpath
    system bin/"sleepytoken", "pin", "Review the changelog"
    assert_equal "- Review the changelog\n", (testpath/"queue.md").read
  end
end
