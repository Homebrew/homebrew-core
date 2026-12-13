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
    manifest_sha256 "a7475917f09e787e00b522e77d5d9f620445b45d8894af9f296d69cc07e34cc2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eb37f9513262b9c2616e8c4b6670e36921c5465d9746f20ba4819a7ec18f874e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eb37f9513262b9c2616e8c4b6670e36921c5465d9746f20ba4819a7ec18f874e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eb37f9513262b9c2616e8c4b6670e36921c5465d9746f20ba4819a7ec18f874e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "caf3751e9004dac3742df32584403df685ffc8026311b1e1903ba64a47e7b23c"
    sha256 cellar: :any,                 x86_64_linux:      "2a9bb5e443139c856e0d52bb0cfb8e24de06f808f3e71bb4b84fc1074c70f6a2"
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
