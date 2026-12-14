class Lego < Formula
  desc "Let's Encrypt client and ACME library"
  homepage "https://go-acme.github.io/lego/"
  url "https://github.com/go-acme/lego/archive/refs/tags/v5.10.3.tar.gz"
  sha256 "03843879c15b7cf37085da7848889d6d27131a62d71f8fdaa0d026da1236833a"
  license "MIT"
  head "https://github.com/go-acme/lego.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fa1e38c440a42b32a149350cf9a227ad48928883621647e32875b6bae8d7af3e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4dee5146f4fec71b3ec8816ed4f95eba75160bfc05a296890a41aee80e6d1d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4dee5146f4fec71b3ec8816ed4f95eba75160bfc05a296890a41aee80e6d1d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4dee5146f4fec71b3ec8816ed4f95eba75160bfc05a296890a41aee80e6d1d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "987b4d3c54c30bdca66a4f1f3fd48540ac83ee6eb8077a7204f005841569c648"
    sha256 cellar: :any,                 x86_64_linux:      "0d60ad4b8d2aaa1cb6c066325af1aed75b6c629b3a8aeffdc54355d0dffac235"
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
