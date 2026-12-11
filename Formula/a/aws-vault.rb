class AwsVault < Formula
  desc "Securely store and access AWS credentials in development environments"
  homepage "https://github.com/ByteNess/aws-vault"
  url "https://github.com/ByteNess/aws-vault/archive/refs/tags/v7.19.5.tar.gz"
  sha256 "a56bf86de09fba6d725846b8fa52667d6fcf0c8deb1c2d0bac95d6617e6a8ba1"
  license "MIT"
  head "https://github.com/ByteNess/aws-vault.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c80fe776f65dbd1f4cdba5ed3ab194d5f41b966b95d6ab8610c3ec475dd99204"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b557e5a6688ba4df3f79890c84c03850087c250b652f1d48ae7a0103e754ad5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fcd2efff368f8930340cee3b9fced6d73349ff9c39130aea1352105da1926e06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "33ef2a0b54413516f3668d8b3e15b001fdd14f41e0001ece9e699b32a415bc47"
    sha256 cellar: :any,                 arm64_linux:       "58a090319f7dd95b6a1cc17797867416218bb6c798aafd9512b02deccba04561"
    sha256 cellar: :any,                 x86_64_linux:      "f073b8095a850008c05077a67c64b14f552cc589a9029b9c479b29e174ce4fc0"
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
