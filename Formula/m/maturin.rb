class Maturin < Formula
  desc "Build and publish Rust crates as Python packages"
  homepage "https://github.com/PyO3/maturin"
  url "https://github.com/PyO3/maturin/archive/refs/tags/v1.17.1.tar.gz"
  sha256 "f951f7477ef10544f31993c7993be2e1206909e341941870cb58f1967a2b475d"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/PyO3/maturin.git", branch: "main"

  bottle do
    manifest_sha256 "392ba1bcfe2d4a74d56a98b464ead55a2d613d8fd0b061ae0544dd8cd30bb0d7"
    sha256 cellar: :any, arm64_golden_gate: "1056df5d7d3eda19cdde4a5c92acad21cd778a4684d7461bda44cedb15e6ce86"
    sha256 cellar: :any, arm64_tahoe:       "01446d8a4e37ee355ca06fb6e68be14fd076c3d861cf5eaa7a55b26c5c31ef09"
    sha256 cellar: :any, arm64_sequoia:     "2800e0659a82d4619617627ae56f54e12eed90cf327e5aa21e5d3578d52486f3"
    sha256 cellar: :any, arm64_linux:       "bf3175cb3b94f3614793772655b7a0c1e4d49b22473824c7c9320d57b8df7dac"
    sha256 cellar: :any, x86_64_linux:      "ce9285706fb8c0615320c55de8a9bfa83e55414c1d648c003dbeecf467e0b7fc"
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
