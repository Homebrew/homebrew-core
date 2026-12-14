class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.3.tar.gz"
  sha256 "6c7d4e526bc85d6cccb767c98fe130889dfd43567ee74add4d742da3885e3571"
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
    manifest_sha256 "cedd0578e8aea8ab85ed73db2269860c7e868653b2c223e3c663b8e9cda94542"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "021f665f2a7fab344b4e1ca27be526a6f72acadcb4e37a16b44cd0d3440814c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35bceba2510b4097b32cb485f7f1aeade9a4c8a07dbf8aba3491df42c805f177"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "be21d6a6c1c85ef018c3110a5b966a2e52d95e1956a75e1a71950125379b362d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2b7ed2e734d8600542a6d030dfefbd9935b46d6da66a0515303086d8352dbe67"
    sha256 cellar: :any,                 x86_64_linux:      "9b25b3d56e22ad8b87fd24be5e1394ff93b952ef9625357094cf88ba063396ac"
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
