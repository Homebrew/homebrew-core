class TrzszGo < Formula
  desc "Simple file transfer tools, similar to lrzsz (rz/sz), and compatible with tmux"
  homepage "https://trzsz.github.io"
  url "https://github.com/trzsz/trzsz-go/archive/refs/tags/v1.2.2.tar.gz"
  sha256 "fdff38d10095adc69ec9915fc7544ced895af7260669765054d6527be33e787c"
  license "MIT"

  bottle do
    manifest_sha256 "bec8a5a29b5eeec51f0b54995e70c6777363f0a96a0798b99335a9075d26e1aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "53213863f041c74bcbb7929dfd16829efa86bcf7ce4e6c1d986733d9b8ff38a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53213863f041c74bcbb7929dfd16829efa86bcf7ce4e6c1d986733d9b8ff38a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53213863f041c74bcbb7929dfd16829efa86bcf7ce4e6c1d986733d9b8ff38a0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ea728f8fa6ea2acb125be988b0de225251e124704bdee84c5c651f126f7a49e"
    sha256 cellar: :any,                 x86_64_linux:      "fe910a0bff259686cf5491046d900fc022365bff152609fa6a55462ce897fae5"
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
