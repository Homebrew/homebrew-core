class Maturin < Formula
  desc "Build and publish Rust crates as Python packages"
  homepage "https://github.com/PyO3/maturin"
  url "https://github.com/PyO3/maturin/archive/refs/tags/v1.17.0.tar.gz"
  sha256 "7720884d604a2bcfa2fc1ba7af160b5937ef57469b58c6e35b7e3c948427df2a"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/PyO3/maturin.git", branch: "main"

  bottle do
    manifest_sha256 "b5cd4dd5c6ab8ba12544300e1ab04928d7cd0abe21bc8c5fbf41be9c4efdf531"
    sha256 cellar: :any, arm64_golden_gate: "22ff520a9f5ad3ffa8bc5136a11954b41682c1ad1a23265ab534a9df6a65fd22"
    sha256 cellar: :any, arm64_tahoe:       "0ff62d23d5a81871ec163337b454d168458c4b33efbece0c36c5261b57f6ec9d"
    sha256 cellar: :any, arm64_sequoia:     "da8e000471b823521d23b1ef2ab940858cba5c74b62bbb07fc649fc88fc42346"
    sha256 cellar: :any, arm64_linux:       "5d566fcb088c9f39b9f7c0c2cddfa7e0e5004d6d29557c8036202b259ca0ee1c"
    sha256 cellar: :any, x86_64_linux:      "cbda6c88b51c064acd33315c970da948c0aec88133b1c721e8f5d983ae69f6a5"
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
