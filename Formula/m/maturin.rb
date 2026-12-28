class Maturin < Formula
  desc "Build and publish Rust crates as Python packages"
  homepage "https://github.com/PyO3/maturin"
  url "https://github.com/PyO3/maturin/archive/refs/tags/v1.17.3.tar.gz"
  sha256 "d5ba11e9c549415fb8997c5d3cc2576d13a3d0f6c1293d1c330f080abed63d23"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/PyO3/maturin.git", branch: "main"

  bottle do
    manifest_sha256 "da929912892d47842067abceb3cac55d4e9df3ac8b0b6d061e7a9c7ab9252bca"
    sha256 cellar: :any, arm64_golden_gate: "8b8384e2e1ae2703c67b298d45541cac6808a737818cf6bad5af3e857ce188c6"
    sha256 cellar: :any, arm64_tahoe:       "75d3f72909c0c690a8a0f7928351502cefe199cd51af392fdb998cba35e5c014"
    sha256 cellar: :any, arm64_sequoia:     "4fe3a2d00ba93678f2b1fd81e2b585f6f11c4183c3c90faa34cf27dac4408ff3"
    sha256 cellar: :any, arm64_linux:       "83dc0ef8c9e46a066aba89bd60ffd073c37a18dda644706214efd141acd5741a"
    sha256 cellar: :any, x86_64_linux:      "c3c254382c8e69bdacbf367e14fbb71f55b5243db1ad145ee31ead39359c9b9e"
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
