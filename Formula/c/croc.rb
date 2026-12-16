class Croc < Formula
  desc "Securely send things from one computer to another"
  homepage "https://github.com/schollz/croc"
  url "https://github.com/schollz/croc/archive/refs/tags/v11.7.4.tar.gz"
  sha256 "e27a943811ced886d652a52682f41816cc02d13a2b6c9fe7eb94fdb2f9f1e440"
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
    manifest_sha256 "495377812731465c9e975e197fe333f61fcbfce0714b6359c2b13c6ae7757c63"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0c2adac02bd25ca0d8cfbc0972f3801dc46ec84a4762d8dcc52220db3bdef55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "22b1994cd4b0e0c0b677a193afd705fff25837d1103c792d8df490b621a8c060"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "980a7f65f15db192bd83f5dc8361e1e8cfb04dd03f4bf87f8d7fef445757a644"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7122a3f6f0f30abb3deab03c65c96bceb0ba6efd4d12f789fc6a9bad3a7ec632"
    sha256 cellar: :any,                 x86_64_linux:      "4835cdd299add019d3e883c99f0c015f7eeacfbf9dbbacbb46a40241c3de5169"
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
