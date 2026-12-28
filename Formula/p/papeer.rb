class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.5.tar.gz"
  sha256 "38d098d8468aa449720bcb5a0287051d658e394aba2864bdf426210ad16cfb86"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "f74057e2726d2fe2d9c446f8505e18a13aed5669c7e4f0b0001f09ba8446e0db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92de14493ce3e320aafe37c9d3383f45ffaad78bd41612ac5a9ab225d3bc5b4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92de14493ce3e320aafe37c9d3383f45ffaad78bd41612ac5a9ab225d3bc5b4b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92de14493ce3e320aafe37c9d3383f45ffaad78bd41612ac5a9ab225d3bc5b4b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "935b4789f74dd45d72c3f7a1b35185f81575fff9c0c23fec7c8851989b0b6c59"
    sha256 cellar: :any,                 x86_64_linux:      "00f103afc007b33385895e5a1b36a7094c6210a2fd734d6660d6cbde3f4c9971"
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
