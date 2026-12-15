class Monocle < Formula
  desc "See through all BGP data with a monocle"
  homepage "https://github.com/bgpkit/monocle"
  url "https://github.com/bgpkit/monocle/archive/refs/tags/v1.6.3.tar.gz"
  sha256 "7ee855768e074f92f276a446d500568d00646c5bed0bec89d1141948f2902653"
  license "MIT"

  bottle do
    manifest_sha256 "b200c5ccaf1a04545639de97ba614ba8add9220c9f6460afef7e621830229be5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b41e824da85329da24cf668d48471ef797edefa79222f27466ab4e68c6fc88fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b3f28a7c670a27a1ab3889cb04dadc0b13484ccbcb307a9445b4418976803997"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b881ba77d77817344ea810762ae3b10b786edb1d74c8c2ecc2d7d99c92540011"
    sha256 cellar: :any,                 arm64_linux:       "75486ffac4c50250eb105f1cf40471b9cb6a8998ca7deeb485279e050066034b"
    sha256 cellar: :any,                 x86_64_linux:      "2064e95a4a6178fda0deeb7f2595827f9ff68663a5385bc5d50f43735c0af93f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/monocle time 1735322400 --simple")
    assert_match "2024-12-27T18:00:00+00:00", output
  end
end
