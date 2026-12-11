class Evtx < Formula
  desc "Windows XML Event Log parser"
  homepage "https://github.com/omerbenamram/evtx"
  url "https://github.com/omerbenamram/evtx/archive/refs/tags/v0.16.1.tar.gz"
  sha256 "e5a970bfb5fc7bc1fd6ebfb08a01d16c23d80a75eacb9420b73c6b822cf0e2df"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/omerbenamram/evtx.git", branch: "master"

  bottle do
    manifest_sha256 "ab5ad6d6916c6cdfb451940a0de12268102055edcac94272f962e5b9d8128cb1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "540e5129dee4c22e5030cdf8496925f864f9de3ea7c5222064e78bbdb6fb1f6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54bd3f13e1b13241bf8352d2f92b3f30ecc0c4eb6e410a3f1b7a4c293f9bf4de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5b70d6b1d2a2925478f4c9c20146e43eb30d90fe310e01df94058d223b9b9334"
    sha256 cellar: :any,                 arm64_linux:       "a237afd96b63e98507aee6282419a685069728704a3b52ab772645399b2fa1bc"
    sha256 cellar: :any,                 x86_64_linux:      "ffdfe4929b2d03003fb5907f4e9cd692578858493e3f96ac2b32a47355923bfc"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    pkgshare.install "samples"
  end

  test do
    cp pkgshare/"samples/issue_201.evtx", testpath
    assert_match "Remote-ManagementShell-Unknown",
      shell_output("#{bin}/evtx_dump #{pkgshare}/samples/issue_201.evtx")

    assert_match "EVTX Parser #{version}", shell_output("#{bin}/evtx_dump --version")
  end
end
