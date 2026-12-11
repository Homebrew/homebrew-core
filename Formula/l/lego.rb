class Lego < Formula
  desc "Let's Encrypt client and ACME library"
  homepage "https://go-acme.github.io/lego/"
  url "https://github.com/go-acme/lego/archive/refs/tags/v5.10.0.tar.gz"
  sha256 "550d6879dfd7da01605c2cd763df1c8221466513e1e3c0fcd07a1afdac6205b7"
  license "MIT"
  head "https://github.com/go-acme/lego.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4590da236477d62910802493f53058ad9a8e7df3ab494ed77d32d84b51b828ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aa03faf0d801853075b5fd23e7fcc776e8835660f21d7ab27221b56588895473"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa03faf0d801853075b5fd23e7fcc776e8835660f21d7ab27221b56588895473"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa03faf0d801853075b5fd23e7fcc776e8835660f21d7ab27221b56588895473"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5e394db5fc8d37b5e2af90149457a36d77c46de62fc58822609054e995ddb350"
    sha256 cellar: :any,                 x86_64_linux:      "92340a7e4562e6ffdf2d8dbe795f5ac5f3435c5e3a9c7e9f2edc8b70aa0fcb0a"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    output = shell_output("#{bin}/lego run -a --email test@brew.sh --dns digitalocean -d brew.test 2>&1", 1)
    assert_match "some credentials information are missing: DO_AUTH_TOKEN", output

    (testpath/".lego.yml").write <<~YAML
      challenges:
        dns:
          dns:
            provider: digitalocean
      certificates:
        brew:
          challenge: dns
          domains:
            - brew.test
    YAML
    assert_match "The configuration file is valid", shell_output("#{bin}/lego validate 2>&1")

    assert_match version.to_s, shell_output("#{bin}/lego -v")
  end
end
