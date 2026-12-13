class Evtx < Formula
  desc "Windows XML Event Log parser"
  homepage "https://github.com/omerbenamram/evtx"
  url "https://github.com/omerbenamram/evtx/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "5773f6a1a06e4ac196c1ff08fa2d812d4e0c998519dc01fd557885b283949bec"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/omerbenamram/evtx.git", branch: "master"

  bottle do
    manifest_sha256 "693acc9da8080e01123814b53ab89ef408f952fba5c8884fa8000eca1c358733"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bfeec07ad68f081dfb72b6a09e693e60b16aa0f7181061063643b7050b8fbd3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4c9ddfc247fc1f6161af3dff89e1ee20e16e8aa36a34bf1fcb64f4d4c51bfefb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03970d801e306b74e6c42d095b89a58986c417ddc2ec96ae71e5a31af7c7f26c"
    sha256 cellar: :any,                 arm64_linux:       "e8a9221ded9b163d28108f363c4cdf082be6ba81fb572116557113f843be7a51"
    sha256 cellar: :any,                 x86_64_linux:      "de37af8d6602def809ab669b9e57253864eb5ef02ddc654333196370121853f0"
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
