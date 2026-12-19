class Repl < Formula
  desc "Wrap non-interactive programs with a REPL"
  homepage "http://defunkt.io/repl/"
  url "https://github.com/defunkt/repl/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "d0542404f03159b0d6eb22a1aa4a509714c87c8594fca5121c578d50d950307d"
  license "MIT"

  bottle do
    manifest_sha256 "99f0a3ee077aaa6273403e84edb9673dc3e0c68bdba78d247c0faac451f1efc1"
    sha256 cellar: :any_skip_relocation, all: "497a5e7b673fbd288181f823e1b1a7ba71770b6d3da82bd66ac100c60b0295b3"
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
