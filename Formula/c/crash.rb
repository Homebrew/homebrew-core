class Crash < Formula
  desc "Kernel debugging shell for Java that allows gdb-like syntax"
  homepage "https://web.archive.org/web/20250415141850/https://www.crashub.org/"
  url "https://search.maven.org/remotecontent?filepath=org/crashub/crash.distrib/1.3.2/crash.distrib-1.3.2.tar.gz"
  sha256 "9607a84c34b01e5df999ac5bde6de2357d2a0dfb7c5c0ce2a5aea772b174ef01"
  license "LGPL-2.1-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "60b09cde3b4746204b2ae94bdfe917c2ff9f3387ada582bb6280f1853b03bb1d"
    sha256 cellar: :any_skip_relocation, all: "f2b6a3446992c7b2b38b4db049afc77e08c1eeaa3780d12686e298d4f705420b"
  end

  # Homepage is gone and currently is a for sale domain.
  # Last release on 2015-10-08.
  deprecate! date: "2026-01-29", because: :unmaintained
  disable! date: "2027-01-29", because: :unmaintained

  depends_on "openjdk"

  resource "docs" do
    url "https://search.maven.org/remotecontent?filepath=org/crashub/crash.distrib/1.3.2/crash.distrib-1.3.2-docs.tar.gz"
    sha256 "b3bf1efe50fb640224819f822835e3897c038ab5555049f2279a5b26171178bb"
  end

  deny_network_access!

  def install
    doc.install resource("docs")
    libexec.install Dir["crash/*"]
    bin.install_symlink "#{libexec}/bin/crash.sh"
  end

  test do
    ENV["JAVA_HOME"] = formula_opt_prefix("openjdk")
    assert_match "usage: crash", shell_output("#{bin}/crash.sh -h")
  end
end
