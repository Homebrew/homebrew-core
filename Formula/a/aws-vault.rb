class AwsVault < Formula
  desc "Securely store and access AWS credentials in development environments"
  homepage "https://github.com/ByteNess/aws-vault"
  url "https://github.com/ByteNess/aws-vault/archive/refs/tags/v7.19.4.tar.gz"
  sha256 "ba3e903580a9b3b934d1149a44a2b6dce746da57f9a5905ac91ecd98dad8b69d"
  license "MIT"
  head "https://github.com/ByteNess/aws-vault.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "379bc382ca8559b6de7de969b9aeec8e92b3e6b43021472f25389155efcac110"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b1a67cdae67cea0ed5ab209a24ffdfbf613757b785a8dcc24dbb294c372f5ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfe8a9b96877fe45ff9ba10adbb125efd16c7012cfa0abb037ba4fb86f712087"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4cfe75f8d3ff568c279a7080f0c470afc642ac0f6f36f1227a3a7855973c2114"
    sha256 cellar: :any,                 arm64_linux:       "c62b5ba852a177d44569ebb165c6c0edb2f4e0a8280d339306eeefbae626937a"
    sha256 cellar: :any,                 x86_64_linux:      "7de71eb0022fe105c6d08c09836887597dffc807e71401b7231474d56f1cb013"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}-#{tap.user}")

    zsh_completion.install "contrib/completions/zsh/aws-vault.zsh" => "_aws-vault"
    bash_completion.install "contrib/completions/bash/aws-vault.bash" => "aws-vault"
    fish_completion.install "contrib/completions/fish/aws-vault.fish"
  end

  test do
    assert_match("aws-vault: error: login: unable to select a 'profile', nor any AWS env vars found.",
      shell_output("#{bin}/aws-vault --backend=file login 2>&1", 1))

    assert_match version.to_s, shell_output("#{bin}/aws-vault --version 2>&1")
  end
end
