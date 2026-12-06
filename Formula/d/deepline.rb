class Deepline < Formula
  desc "CLI for Deepline data enrichment and durable plays"
  homepage "https://code.deepline.com"
  url "https://registry.npmjs.org/deepline/-/deepline-0.4.27.tgz"
  sha256 "1e829a66f31d35ce0b85296ec761abf51bfbf19698bb89aea1894271c8f80959"
  license "MIT"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "95472320e9283750579def69c5e977611d8139859ed75facb66942cf616795f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e8c7e78cf01441273905c055aab06d0a9c5cd2bee05dd9bac2f9d54c154ef12a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e8c7e78cf01441273905c055aab06d0a9c5cd2bee05dd9bac2f9d54c154ef12a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e8c7e78cf01441273905c055aab06d0a9c5cd2bee05dd9bac2f9d54c154ef12a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "11652d147155694528b243771ed05e951b344c9b9c31df926ce746b867960796"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e6cbd6a9f2e18213ce0952da024ee4a6d670c7e11977ccdb48fb406dc2ab19a9"
  end

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match '"status": "not connected"',
      shell_output("#{bin}/deepline auth status --auth-scope folder --json")
  end
end
