class Termframe < Formula
  desc "Terminal output SVG screenshot tool"
  homepage "https://github.com/pamburus/termframe"
  url "https://github.com/pamburus/termframe/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "54f12bb7f724f6fb7806222261942ea4533bf361339b444bc129fb39a2d89ff9"
  license "MIT"
  head "https://github.com/pamburus/termframe.git", branch: "main"

  bottle do
    manifest_sha256 "0262f0f2cb3fba5b13f02ac4cfcb924aac540477bb9c72938f41f3d62dc0e9e1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d7844a7d511f35df30c7b0210828317acecf0403e4db29249f9c74cd7dcf3433"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "144da9fd46e07960915b2f8e6b499810e1ead9e95f49be59ab71c85892239436"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c6c42769b5093a9624b0b92467171bc8740a06dbbb5cd2622c393ced66153fa"
    sha256 cellar: :any,                 arm64_linux:       "80c6d33d8508fa520151693850ba8bbc5458ff4421e2609052e469351507cdc9"
    sha256 cellar: :any,                 x86_64_linux:      "3203ae7d7ef34ca7c16b1c55d2e4077ffda23368d81d97d921f82cdb947e5d2b"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # `test do` block downloads fonts.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    system bin/"termframe", "-o", "hello.svg", "--", "echo", "Hello, World"
    assert_path_exists testpath/"hello.svg"
  end
end
