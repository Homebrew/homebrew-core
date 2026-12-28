class AwsVault < Formula
  desc "Securely store and access AWS credentials in development environments"
  homepage "https://github.com/ByteNess/aws-vault"
  url "https://github.com/ByteNess/aws-vault/archive/refs/tags/v7.19.7.tar.gz"
  sha256 "aff186f405224fbc52baf71d9db1697c89ddb3297f04c2765aa6aec2e0cfd0d0"
  license "MIT"
  head "https://github.com/ByteNess/aws-vault.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ec4f17248a19a48bf53d214c642601f3f8f38f2230875c1ec61b414585ad2346"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "07f2306487699fdd99fd2b1544240fa3dc364f50e45fa5dc9df9b87785461e21"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92d2d820c484664a37aeae943b175777d145d622085d07994c4d54d90d2f0cc5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d2d6f947141d3e0a5322e5a30b141a117ab26dc917be9312f8d26b7fd768f575"
    sha256 cellar: :any,                 arm64_linux:       "55edd9f8e57969b4131055de8ab7b0f542ce567e2e4591a1424b290b98dfb139"
    sha256 cellar: :any,                 x86_64_linux:      "1c44374a0bf9bc885cad9021c250a5ce657ee3db970fcd030334d54272007bf1"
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
