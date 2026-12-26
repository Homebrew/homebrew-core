class Papeer < Formula
  desc "Convert websites into eBooks and Markdown"
  homepage "https://papeer.tech"
  url "https://github.com/lapwat/papeer/archive/refs/tags/v0.9.3.tar.gz"
  sha256 "a883b3dd21c86ca8efd87f4cf703277c5241f1b95d7c29325dc2d92d947b6767"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "9550b2935495025725a75157b56ee851bb28ffb3aa219781e656b077e779c7fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f677deb6f46c5b5cbe2d1907f01539dbb67e434284968b7667173e3e0ad6843a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f677deb6f46c5b5cbe2d1907f01539dbb67e434284968b7667173e3e0ad6843a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f677deb6f46c5b5cbe2d1907f01539dbb67e434284968b7667173e3e0ad6843a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "829eaccdd2b4688f5fa230a79707be726f00956ac76cd373abd67703af6ef28e"
    sha256 cellar: :any,                 x86_64_linux:      "ae183f8e625f0c2bbf4e7f085b07085858514a4f01a26ba2f0e29b31e028665f"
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
