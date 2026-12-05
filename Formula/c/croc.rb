class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.6.8.tar.gz"
  sha256 "1826c2600536cd73ca8a9b28fdaa15271dc71d9c881a6891b0dd9ed08c586ad2"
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
    manifest_sha256 "1972825b66e917ff4fc7d6006f36485d4b9b781180097eb5a0361d51a5cba01b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9d98646da8b0e1c148167b725b9e2104a1371f0b6f464dc112f8eacbd1d0469"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "734ca8839d115228e991dcfe1d52c0e211538a333ab91c3ffbfed74b83c676c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "306ab23586d6e2aa81e67fa2d23d5f6e362578b612b80cd0e123cb57ce433b7d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "81964fc32a3238a7598504fdf205cc42f3f9f538bf08da08ecc5bd513422211f"
    sha256 cellar: :any,                 x86_64_linux:      "fd401eb2e0bdac096840c11e30f99d2422ae723f5a0aa49b41a4cad08f129287"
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
