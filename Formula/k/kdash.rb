class Kdash < Formula
  desc "Simple and fast dashboard for Kubernetes"
  homepage "https://kdash-rs.github.io/"
  url "https://github.com/kdash-rs/kdash/archive/refs/tags/v2.1.2.tar.gz"
  sha256 "b93175c2ad9dd3dfba475ef6299ee2bcd625bfb6f30205fdeb3ba7a669909307"
  license "MIT"
  head "https://github.com/kdash-rs/kdash.git", branch: "main"

  bottle do
    manifest_sha256 "91a1fd7e8c5625ca0ea4e21d96827c82cfa5316f2f8a9e4191e72b6a50207c07"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c23341efb041194a26eba041100b4b3596f019b1156be1d905bbac735a2fe70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c1bc548851c885138af35dd447c7dedb523e4fa8e12d4738a7fddc9624c955e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ae9586f22e9ce5cafd15b2b94e85f65ae5030148704028b78bd3f1743aa76f8e"
    sha256 cellar: :any,                 arm64_linux:       "c2e08b222a4352c2c9c66a315e321c4707d44072cbca6bfc373e35c78fcea6f0"
    sha256 cellar: :any,                 x86_64_linux:      "727e6973756e34b8addcaa2ec4c2db8e61dbfb45ff814d5a7bd2854957fe5199"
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
    assert_match version.to_s, shell_output("#{bin}/kdash --version")

    require "pty"
    output_log = (testpath/"output.log")
    r, w, pid = PTY.spawn("#{bin}/kdash", [:out, :err] => output_log.to_s)
    r.winsize = [80, 130]
    w.write "\e[80;130R"
    sleep 1
    r.close
    w.close
    output = output_log.read.gsub(%r{\e\[[\d;?]*[ -/]*[@-~]}, "")
    assert_match "Active Context", output
    assert_match "Resources", output
  ensure
    Process.kill("TERM", pid)
    Process.wait(pid)
  end
end
