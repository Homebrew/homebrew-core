class Maturin < Formula
  desc "Build and publish Rust crates as Python packages"
  homepage "https://github.com/PyO3/maturin"
  url "https://github.com/PyO3/maturin/archive/refs/tags/v1.17.3.tar.gz"
  sha256 "d5ba11e9c549415fb8997c5d3cc2576d13a3d0f6c1293d1c330f080abed63d23"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/PyO3/maturin.git", branch: "main"

  bottle do
    manifest_sha256 "ec9882e8636491758bb571d1f3b132d97cbdc0e701e28d55bd0a2486869cc11c"
    sha256 cellar: :any, arm64_golden_gate: "94941f44cb4a06588cf4adea84aa39073f577b7fbc22c9b7701fde0253963bc0"
    sha256 cellar: :any, arm64_tahoe:       "f9ad9e8b38cc8ce221e51f83f1c6e22b91d1d877b8b63c3932b37f1c872fbaee"
    sha256 cellar: :any, arm64_sequoia:     "2e9429cd5166120ccc8e8f61d7f7fd97ddffcd775ca2d96cdf1a2c5d0831aeb1"
    sha256 cellar: :any, arm64_linux:       "b24be75e921f7a34cd5373b81fec7f54e053cb8e0f55e41d93905e43d883e781"
    sha256 cellar: :any, x86_64_linux:      "2157ef68f0d58f1f9f748efd9dc00f07dd9639b66a3ee2168b98a683a5ddcabf"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => [:build, :test]
  depends_on "python@3.15" => :test
  depends_on "xz"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"maturin", "completions")

    python_versions = Formula.names.filter_map do |name|
      Version.new(name.delete_prefix("python@")) if name.start_with?("python@")
    end.sort

    newest_python = python_versions.pop
    newest_python_site_packages = lib/"python#{newest_python}/site-packages"
    newest_python_site_packages.install "maturin"

    python_versions.each do |pyver|
      (lib/"python#{pyver}/site-packages/maturin").install_symlink (newest_python_site_packages/"maturin").children
    end
  end

  test do
    system "cargo", "init", "homebrew", "--name=brew", "--bin"
    cd "homebrew" do
      system bin/"maturin", "build", "-o", "dist", "--compatibility", "off"
      system python3, "-m", "pip", "install", "brew", "--prefix=./dist", "--no-index", "--find-links=./dist"
      system python3, "-c", "import maturin"
    end
  end
end
