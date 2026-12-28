class Repl < Formula
  desc "Wrap non-interactive programs with a REPL"
  homepage "http://defunkt.io/repl/"
  url "https://github.com/defunkt/repl/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "d0542404f03159b0d6eb22a1aa4a509714c87c8594fca5121c578d50d950307d"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "021e6442ae613742702c028ff789ec981dda1ce23031b38c277f2f65a2824f28"
    sha256 cellar: :any_skip_relocation, all: "bad9c7aeec82ba329a710f05e81d125f57ab1259aabd5600e1f58a532e76d7c7"
  end

  deprecate! date: "2026-12-19", because: :unmaintained
  disable! date: "2027-06-19", because: :unmaintained

  depends_on :macos # not compatible with Ruby 3.2+

  conflicts_with "nmh", because: "both install `repl` binaries"

  deny_network_access!

  def install
    # Need old Ruby
    inreplace "bin/repl", %r{^#!/usr/bin/env ruby$}, "#!/usr/bin/ruby"

    bin.install "bin/repl"
    man1.install "man/repl.1"
  end

  test do
    pipe_output("#{bin}/repl git", "init", 0)
  end
end
