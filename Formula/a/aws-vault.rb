class AwsVault < Formula
  desc "Securely store and access AWS credentials in development environments"
  homepage "https://github.com/ByteNess/aws-vault"
  url "https://github.com/ByteNess/aws-vault/archive/refs/tags/v7.19.6.tar.gz"
  sha256 "4dd9425319ec892720ef023f62cebb69465d6436959a52b4de8b25b1cb5c5643"
  license "MIT"
  head "https://github.com/ByteNess/aws-vault.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "664213ca098221615a20c0d4c7fdf3bdd7500f1e3034f4fd4bb9d9e9efb11fab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca65e65cc9e3fda3226c1af47097490d0148aecb1d679ce2fce2f704826a5054"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "841536110f800daff8f5d31aa1260ae63bc3fc8def4d52f98bec0c37dd85697e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac6088179c33bcc952054f1a2ce6f0e8fe3c8ca681320366e6709bd2ea56230e"
    sha256 cellar: :any,                 arm64_linux:       "65596c1289f31b851bd148017e875c9cf8b4e1051f9d4f0f5e4dd05d3bd3a4f5"
    sha256 cellar: :any,                 x86_64_linux:      "c92ce188a312cdef0835fe04a90cfa228c121baac24284183439f5de57784374"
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
