class Hugo < Formula
  desc "Configurable static site generator"
  homepage "https://gohugo.io/"
  url "https://github.com/gohugoio/hugo/archive/refs/tags/v0.172.2.tar.gz"
  sha256 "e71394949de4599b0fe50cc5bf143e8fca0d0bd4c791bfb96906cb7b36a01bd0"
  license "Apache-2.0"
  head "https://github.com/gohugoio/hugo.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9f4aa918fd4e8cdd05606d77d53b63776b774f3941d7143df1eb3746c0b94e95"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f30faa025710c128c3ed0a34d00c21893fd8f91388e0ad2a3309c629d944d6c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f30faa025710c128c3ed0a34d00c21893fd8f91388e0ad2a3309c629d944d6c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f30faa025710c128c3ed0a34d00c21893fd8f91388e0ad2a3309c629d944d6c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d4302ff263c33a1dd63b18ee271c24f5272c67f48b6904634820eb837ca848e4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "9362006718c3edf4d68d83767851a4c693ad17c087c8956c444f1fdf9e3cd652"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = %W[
      -X github.com/gohugoio/hugo/common/hugo.commitHash=#{tap.user}
      -X github.com/gohugoio/hugo/common/hugo.buildDate=#{time.iso8601}
      -X github.com/gohugoio/hugo/common/hugo.vendorInfo=#{tap.user}
    ]
    tags = %w[withdeploy]
    system "go", "build", *std_go_args(ldflags:, tags:)

    generate_completions_from_executable(bin/"hugo", shell_parameter_format: :cobra)
    system bin/"hugo", "gen", "man", "--dir", man1
  end

  test do
    site = testpath/"hops-yeast-malt-water"
    system bin/"hugo", "new", "site", site
    assert_path_exists site/"hugo.toml"

    assert_match version.to_s, shell_output("#{bin}/hugo version")
  end
end
