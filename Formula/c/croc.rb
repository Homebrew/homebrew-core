class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.5.tar.gz"
  sha256 "431ac4c914ee8dd4ff4a0557a683000da47c5a7dcdb4f22a8a99ea48cf717e99"
  license "MIT"
  head "https://github.com/schollz/croc.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "69f3794f3498aa718e674ea2f2232ea5fd80d7d22584cb850e94080701a4e38a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13aaa62a085fef0808b52757aa68b6928c37b447b8237866864b516acade59aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e4d53b4832b770808d6c49d7ec726b47a559611b6d1c9af90db044969ad4875"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a75a3bb2db014945dc2d3be34414c3165cf7cb5abda2c0643306c90f0a2f607c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f1823c7ff9809ec6703a689f5ce5699558772d079732ef67a7a0d444e5bc803"
    sha256 cellar: :any,                 x86_64_linux:      "1907a063c646124fb0afb863cb2198a80a534e3993a49ec033c91df82c5c278a"
  end

  depends_on "go" => :build

  # `test do` block runs a local relay
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    # As of https://github.com/schollz/croc/pull/701 an alternate method is used to provide the secret code
    ENV["CROC_SECRET"] = "homebrew-test"

    ports = [free_port, free_port]

    require "pty"
    pid = PTY.spawn(bin/"croc", "relay", "--ports", ports.join(",")).last
    sleep 3

    pid_send = PTY.spawn(bin/"croc", "--relay=localhost:#{ports.first}", "send",
                                     "--no-local", "--text=mytext", "--transfers=1").last
    sleep 3

    output = shell_output("#{bin}/croc --relay localhost:#{ports.first} --overwrite --yes")
    assert_match "mytext", output
  ensure
    Process.kill("TERM", pid_send)
    Process.kill("TERM", pid)
    Process.wait(pid_send)
    Process.wait(pid)
  end
end
