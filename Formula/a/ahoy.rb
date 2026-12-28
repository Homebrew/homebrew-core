class Ahoy < Formula
  desc "Creates self documenting CLI programs from commands in YAML files"
  homepage "https://ahoy-cli.github.io/"
  url "https://github.com/ahoy-cli/ahoy/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "d61d685c5a45d5a832f59e83888aa8976128ddd65ca32e9edff6c35b53fbf9d2"
  license "MIT"
  head "https://github.com/ahoy-cli/ahoy.git", branch: "master"

  bottle do
    manifest_sha256 "be607e5ea9aa038d074ac92ac47b7533b50cd59639f42d6dbaad36529ce20e38"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd59067a40084a8cce80d9e84303996289bce2ef16ab5c0fb53c7fe3a14e3d60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fd59067a40084a8cce80d9e84303996289bce2ef16ab5c0fb53c7fe3a14e3d60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fd59067a40084a8cce80d9e84303996289bce2ef16ab5c0fb53c7fe3a14e3d60"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bbeb83ac3ed6f3e3ef5d7afcbc7301fe9df18a82fffc69187693af7375023902"
    sha256 cellar: :any,                 x86_64_linux:      "685b1ae69398c31d8dcee2455710acf5180dd910ddce531bbe2de265c7ea7f35"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}-homebrew")
  end

  test do
    (testpath/".ahoy.yml").write <<~YAML
      ahoyapi: v2
      commands:
        hello:
          cmd: echo "Hello Homebrew!"
    YAML
    assert_equal "Hello Homebrew!\n", shell_output("#{bin}/ahoy hello")

    assert_equal "#{version}-homebrew", shell_output("#{bin}/ahoy --version").strip
  end
end
