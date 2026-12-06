class TrzszGo < Formula
  desc "Simple file transfer tools, similar to lrzsz (rz/sz), and compatible with tmux"
  homepage "https://trzsz.github.io"
  url "https://github.com/trzsz/trzsz-go/archive/refs/tags/v1.2.1.tar.gz"
  sha256 "70c34280e942eb235267b0dbbf3782617896f8a496ef067e7b0da06bf7410629"
  license "MIT"

  bottle do
    manifest_sha256 "642698d0e0954aed8444b08e72564912117f4ae61c891e35f52870d9840f0588"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7bb5010834ec3810ba68eb035c1d2a69b8f6c6b11dc986ed1fe891dead55bdea"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7bb5010834ec3810ba68eb035c1d2a69b8f6c6b11dc986ed1fe891dead55bdea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7bb5010834ec3810ba68eb035c1d2a69b8f6c6b11dc986ed1fe891dead55bdea"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bff551735cc8613b2467a5cdda95d13ded9dd543542008ad6b8753e69421de56"
    sha256 cellar: :any,                 x86_64_linux:      "24097b293026ba7c88aee9f6a1b966179d2bc725393b5f004f9791c43a30d6b8"
  end

  depends_on "go" => :build

  conflicts_with "trzsz", because: "both install `trz`, `tsz` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"trz"), "./cmd/trz"
    system "go", "build", *std_go_args(output: bin/"tsz"), "./cmd/tsz"
    system "go", "build", *std_go_args(output: bin/"trzsz"), "./cmd/trzsz"
  end

  test do
    assert_match "trzsz go #{version}", shell_output("#{bin}/trzsz --version")
    assert_match "trz (trzsz) go #{version}", shell_output("#{bin}/trz --version 2>&1")
    assert_match "tsz (trzsz) go #{version}", shell_output("#{bin}/tsz --version 2>&1")

    assert_match "Wrapping command line to support trzsz", shell_output("#{bin}/trzsz 2>&1")
    touch "tmpfile"
    assert_match "Not a directory", shell_output("#{bin}/trz tmpfile 2>&1", 254)
    rm "tmpfile"
    assert_match "No such file", shell_output("#{bin}/tsz tmpfile 2>&1", 255)
  end
end
