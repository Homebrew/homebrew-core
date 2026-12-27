class Jd < Formula
  desc "JSON diff and patch"
  homepage "https://github.com/josephburnett/jd"
  url "https://github.com/josephburnett/jd/archive/refs/tags/v2.5.1.tar.gz"
  sha256 "8b9a8309e126eecc4d24ae16d10fc0a5a0c01cde00505d15c009a4a54bfdcd68"
  license "MIT"
  head "https://github.com/josephburnett/jd.git", branch: "master"

  bottle do
    manifest_sha256 "bc8335e3e928598e3bb2c3ab13b716590eb3179fa34033754cb9958f276987f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6be24b108c5f4c4adb452a8b4859ca23b6f869d078c07e2bd561a429f8222f3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6be24b108c5f4c4adb452a8b4859ca23b6f869d078c07e2bd561a429f8222f3f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6be24b108c5f4c4adb452a8b4859ca23b6f869d078c07e2bd561a429f8222f3f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e85d41ea9fb4899de4d2957ba0ce6bda0d7a289b3304bf29c6f1c7678f7c0da7"
    sha256 cellar: :any,                 x86_64_linux:      "1ac57111ccd235403337c2001060ead2291e2dc7438bcdc4b0cb94f3d3f33c1d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./v2/jd/main.go"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/jd --version")

    (testpath/"a.json").write('{"foo":"bar"}')
    (testpath/"b.json").write('{"foo":"baz"}')
    (testpath/"c.json").write('{"foo":"baz"}')
    expected = <<~EOF
      ^ {"file":"a.json"}
      @ ["foo"]
      - "bar"
      + "baz"
    EOF
    assert_equal expected, shell_output("#{bin}/jd a.json b.json", 1)
    assert_empty shell_output("#{bin}/jd b.json c.json")
  end
end
