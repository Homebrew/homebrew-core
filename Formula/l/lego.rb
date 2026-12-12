class Lego < Formula
  desc "Let's Encrypt client and ACME library"
  homepage "https://go-acme.github.io/lego/"
  url "https://github.com/go-acme/lego/archive/refs/tags/v5.10.2.tar.gz"
  sha256 "04805cde4c0f15c4da48786f0e508e4e1460d0f0f4d49f2ed4376e77b8febc8c"
  license "MIT"
  head "https://github.com/go-acme/lego.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c6d1db67050c20924990063e5f005cf21f039ea0426a7dab10e0ead536166c89"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a265dd0f38ae982390372c662a51813bfe9ceef02f2d667252d76bc2c91303b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a265dd0f38ae982390372c662a51813bfe9ceef02f2d667252d76bc2c91303b6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a265dd0f38ae982390372c662a51813bfe9ceef02f2d667252d76bc2c91303b6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3798e36e25ae5b20540252e0366856c52fa55747cad62639cd11ab75402db83f"
    sha256 cellar: :any,                 x86_64_linux:      "a3f5b84b22a8db690493b3753b27e3ce37b042e96b2e84de095959076481440b"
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
