class Muffet < Formula
  desc "Fast website link checker in Go"
  homepage "https://github.com/raviqqe/muffet"
  url "https://github.com/raviqqe/muffet/archive/refs/tags/v2.11.13.tar.gz"
  sha256 "8019d59a969c72c0a1de4521bc5a7873f19efbbb5466e9f91d2c9fc10f49f972"
  license "MIT"
  head "https://github.com/raviqqe/muffet.git", branch: "main"

  bottle do
    manifest_sha256 "b8ddb872b69b758b0ff27b6d180ddf7bee1a24d52df396bc68c0cf28757b5f3a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9adce8cc23fa41762387c049262143a31d4dd6b7824e3c59a0166882e853133b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9adce8cc23fa41762387c049262143a31d4dd6b7824e3c59a0166882e853133b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9adce8cc23fa41762387c049262143a31d4dd6b7824e3c59a0166882e853133b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c4ea6300de53c1dce3ff25a72f880f24554668b378b0df75843f54dc58416294"
    sha256 cellar: :any,                 x86_64_linux:      "dd9f2da0f294d3e429379a726ffdea30eb7410a2d5370f01f27e50705c723c68"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/muffet --version")

    expected = "failed to fetch root page: lookup does.not.exist"
    assert_match expected, shell_output("#{bin}/muffet https://does.not.exist 2>&1", 1)
  end
end
