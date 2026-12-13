class Sleepytoken < Formula
  desc "Schedule overnight tasks for AI coding agents"
  homepage "https://github.com/erkamyaman/sleepytoken"
  url "https://github.com/erkamyaman/sleepytoken/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "89ba9e43ec1df7c8c1db6a8f6fd54d25204723c62125e08ce08e9fa3a83f840d"
  license "MIT"
  head "https://github.com/erkamyaman/sleepytoken.git", branch: "main"

  bottle do
    manifest_sha256 "17c7d2056f4f6518948212e2a24f1ef9350ecdbab5840e2c847e8e7b5722b778"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff0359465d5872bcffd69f8df27e54ac28c46239ee4f42a17a677208123f8670"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39b6d774da203baade201b200e19667ac6059a8df706efd2a26a7a25624352d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "023b6df36bcfa78864a0cccde7f297f14e89ea4f2cbdfd3c6af22c83927da778"
    sha256 cellar: :any,                 arm64_linux:       "0349f2015fcb8b1b88ffc863bcca051e52ca648368ef27acd68848c3a10b24b9"
    sha256 cellar: :any,                 x86_64_linux:      "5d94cde7a48ad124793830e35e487e21474a74180b057d259a699b65a6665dc1"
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
