class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.2.tar.gz"
  sha256 "c1da05749622cc3fdf9a16f793c2714fb23ce6faf8eef13607bb69b7770996d6"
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
    manifest_sha256 "a7206cfcac16bc2af03decec3ce4fab677229a632245c5d929008262e22ec5a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a08a76527773537f238b2c3a3e193004b944e54004dfead2a657747771a3d47"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b1ff855bb8e6ff2519ba3faa78268c3e8835b45421f67cf2650ed16a16cf694d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0475c6ef44a40231a257162dcab4fd27c3343f4302271991e7d83db75ab3e4a4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e3366b28f166ec4f18096496ba229dee7bd75c1a0be1857cc4b22a94e9eba2d7"
    sha256 cellar: :any,                 x86_64_linux:      "91f7096b1dd114cb6195df66221a6f71e7886a18b9c3c1ec20bd3018b43bda38"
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
