class AwsVault < Formula
  desc "Securely store and access AWS credentials in development environments"
  homepage "https://github.com/ByteNess/aws-vault"
  url "https://github.com/ByteNess/aws-vault/archive/refs/tags/v7.19.8.tar.gz"
  sha256 "4469e9636ae10821029a9809bb07e5fe9119c4672a1b1d1976f36e770cab9bae"
  license "MIT"
  head "https://github.com/ByteNess/aws-vault.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c3a9735f0c31f38ead4fe1e4fcc51f2a25d73f674140e11b79da87079df75366"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "74a5a0c6137c57326639471be51e87f4d4f0e361480dcec3ac02e0165434ad95"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "58f1f70b772278f2e07834d59667400fd6ea07791939a773c5b5f3fd0de3732d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9324221f5b8397d864fa9ae2092ca0192ebf97db7144310c5df343992d4c949e"
    sha256 cellar: :any,                 arm64_linux:       "3d5adcfca67f0568b773e8c374cec98de2a0f9fad571386312683b8a0e59d14f"
    sha256 cellar: :any,                 x86_64_linux:      "6cee6b7aeb135c5490018317cc5e9f6447a3dc2d0730126c5e9993f9091cb5cd"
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
