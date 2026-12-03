class AwsVault < Formula
  desc "Securely store and access AWS credentials in development environments"
  homepage "https://github.com/ByteNess/aws-vault"
  url "https://github.com/ByteNess/aws-vault/archive/refs/tags/v7.19.3.tar.gz"
  sha256 "2ba1c8cbf9ec67fc2151eb3f23c2d2a5859a651c96ce4b5d65056cddfee47138"
  license "MIT"
  head "https://github.com/ByteNess/aws-vault.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6ec8771ac6e7c61f63aa94c026b017566b0404ff1be0f275b2354dc7702b3fb8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e72b341d0d47705a8b91c3e9df6a1edd78c4681f300a8db8048bb7250153e1e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f7f7b3e2bd4ea174566f865dfa14cdbd6282e35aee1d608c56f5c18890e3efa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53f418aa81ff9f96effcb96951df33084793c4635c3db716a543f72181a550d1"
    sha256 cellar: :any,                 arm64_linux:       "f4164e879450b4dc708bb20f5d55b81c8078eae0b6524549dacf3334a1f92357"
    sha256 cellar: :any,                 x86_64_linux:      "d7f237db496f2888bec652e2fbc69f053b59cb7a6168592589abebe383e55beb"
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
