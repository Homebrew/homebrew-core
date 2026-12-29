class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.5.tar.gz"
  sha256 "38d098d8468aa449720bcb5a0287051d658e394aba2864bdf426210ad16cfb86"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "474e4a5f425d6ab638de9dc3f9cd1e2c3f55c640c0aec593ce6495990ac3b208"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df9372bc1888987a1f082370625cdcdd1cdb27f201f4209a1f0dc8fdbe3c6b81"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df9372bc1888987a1f082370625cdcdd1cdb27f201f4209a1f0dc8fdbe3c6b81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df9372bc1888987a1f082370625cdcdd1cdb27f201f4209a1f0dc8fdbe3c6b81"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4393319c54a9f0ae6890cc288cdf8a0e5993459665b314337a815b60872ccb85"
    sha256 cellar: :any,                 x86_64_linux:      "2cf190e43680882c2adc24f9708ed9996da4dea96bd1222e57964b8dba00372b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"papeer", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/papeer version")

    output = shell_output("#{bin}/papeer list https://12factor.net/ --selector='section.concrete>article>h2>a'")
    assert_match "8  VIII. Concurrency", output
  end
end
