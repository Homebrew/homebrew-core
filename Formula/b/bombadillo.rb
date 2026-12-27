class Bombadillo < Formula
  desc "Non-web browser, designed for a growing list of protocols"
  homepage "https://bombadillo.colorfield.space/"
  # Using git checkout to avoid Gitea upgrades impacting git archive tarballs.
  url "https://tildegit.org/sloum/bombadillo.git",
      tag:      "2.4.0",
      revision: "30e550c183b197300299640bcb51f73d94244a4e"
  license "GPL-3.0-or-later"
  head "https://tildegit.org/sloum/bombadillo.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "72185d984eaaa6539a0be3650e4eac5cf878d29a32f4c95faac7c8a56058140d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "08f82189c90c04031eb945de7d8e5b0edc159476405f47361a56a1d6138c6cf9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a24dcbfe794c273ee102dd79be8061b883dfbfbb346e8b2fe2f422703bf812c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d60bf1f21559d46388bc36163c9c00985aa39310bc962634a2ed0a6ef57f6674"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b11f3d6c01fef60f71b3e79da70508cd7978596b3753d327a837ca6104e22c6c"
    sha256 cellar: :any,                 x86_64_linux:      "6f91f0bd5c7cb9324f15c12221df0bcdd894cc45d4bcc7d982e257c21ad5f59f"
  end

  depends_on "go" => :build

  # `test do` block browses a remote gopher server
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    require "pty"
    require "io/console"

    output_log = testpath/"output.log"
    r, w, pid = PTY.spawn(bin/"bombadillo", "gopher://bombadillo.colorfield.space", [:out, :err] => output_log.to_s)
    r.winsize = [43, 80]
    sleep 1
    w.write "q"
    begin
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end

    status = PTY.check(pid)
    refute_nil status
    assert status.success?
    assert_match "Bombadillo is a non-web browser", output_log.read
  end
end
