class Ubi < Formula
  desc "Universal Binary Installer"
  homepage "https://github.com/houseabsolute/ubi"
  url "https://github.com/houseabsolute/ubi/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "d69f20b6ceeb0a116847bddb4a1d06357237238894dc92975ecf51070e7c5742"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/houseabsolute/ubi.git", branch: "master"

  bottle do
    manifest_sha256 "e6b2fd41193d4ad8fb801150ab5c9446c39201403bf39bda03a975d5ddaa55da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e4e20fd62017c3ef78af33d3143d6d7d5bc8c3c2ecf80830412c1342f87694b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b7ca3f7df66309472e8cebc4d5f6b98a10b9a218c7665869eb0e6ee6a2971332"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1f227839233296edf0bc9dc8e50f2343bef8ece53665a991364be068206a275"
    sha256 cellar: :any,                 arm64_linux:       "dbce4e1cce2252dc780af5e0e2a554638ea09f107e81fdce82f7730b95ba6912"
    sha256 cellar: :any,                 x86_64_linux:      "e8b298269cf523a253f9563125935e812176fdd4b9cde6effd551f661ab59179"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "xz" # required for lzma support

  uses_from_macos "bzip2"

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "ubi-cli")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ubi --version")

    system bin/"ubi", "--project", "houseabsolute/precious"
    system testpath/"bin/precious", "--version"
  end
end
