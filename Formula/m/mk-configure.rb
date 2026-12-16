class MkConfigure < Formula
  desc "Lightweight replacement for GNU autotools"
  homepage "https://github.com/cheusov/mk-configure"
  url "https://downloads.sourceforge.net/project/mk-configure/mk-configure/mk-configure-0.40.3/mk-configure-0.40.3.tar.gz"
  sha256 "3b70b7ffe817a386b13bca7f685fb068d7fd7925a51c9710a8557487d5f1c732"
  license all_of: ["BSD-2-Clause", "BSD-3-Clause", "MIT", "MIT-CMU"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/mk-configure[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "90085415939254ec3f67d7f900f37fb5f87e50416a7635e2b79da7ab15689e1d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40f0dd111b5c6402095d614808922a64130ba1b4219f7edce8e4f1353d6c30fb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dd756869a57b142ae336d19089210627d5fa0afb7dc0a84952d5c09ed1ea5b37"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b3584303307114f47b198c72bbc32d1e7d202510ae40c255d6ca721799297eb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f02070cb72384788e40781c84f7a8ac1877b1a6e5532d6b56464ecdad2235cd4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5ec77c3b428c8f77c58ab79a12afa526c35e977d486d2aada94529a9c213d88f"
  end

  depends_on "bmake"
  depends_on "makedepend"

  deny_network_access!

  def install
    ENV["PREFIX"] = prefix
    ENV["MANDIR"] = man

    system "bmake", "all"
    system "bmake", "install"
    doc.install "presentation/presentation.pdf"
  end

  test do
    system bin/"mkcmake", "-V", "MAKE_VERSION", "-f", File::NULL
  end
end
