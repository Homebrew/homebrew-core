class Pdfcrack < Formula
  desc "PDF files password cracker"
  homepage "https://pdfcrack.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/pdfcrack/pdfcrack/pdfcrack-0.22/pdfcrack-0.22.tar.gz"
  sha256 "4ecfa753181c88a5ea316d204dfc506e920a9d610db5e427fff37836395c3a67"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "7a17d51c647e7b2b98cee4375fce19b9cfc3f247b203c6f50cd10ddf2373fe96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d2bc09c718d44891d8808cd7c960ea2496dc73635298c2b471272fa569ca9920"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "267da806153f3d52c9d08a9d941832de2c4d650220b3965469deac24eb5c7c26"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b0c4c92783e7280f29b8e639f4671d4c9a4ebb00741a75053e1b265e34d2e77"
    sha256 cellar: :any,                 arm64_linux:       "6e74cb44b4a6e87dd04ecbbd5481ff3e1df06c26ab5fc1c553df3d115f2a117b"
    sha256 cellar: :any,                 x86_64_linux:      "5d56ff9bc5c06b4231295f31f84a0ac6e565a05e531bd775259e5edc94aa9e53"
  end

  deny_network_access!

  def install
    system "make", "all"
    bin.install "pdfcrack"
  end

  test do
    system bin/"pdfcrack", "--version"
  end
end
