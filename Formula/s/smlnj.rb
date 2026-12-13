class Smlnj < Formula
  desc "Compiler and programming system for Standard ML"
  homepage "https://www.smlnj.org/"
  url "https://smlnj.org/dist/working/2026.3/smlnj-arm64-unix-2026.3.tgz"
  sha256 "7d5826317a8be3a0b347cf4001d5354b9dfdc319f80c26e2c21f265de55154e1"
  license "BSD-3-Clause"
  head "https://github.com/smlnj/smlnj.git", branch: "main"

  livecheck do
    url :homepage
    regex(%r{href=["']?[^"' >]*dist/working/v?(\d+(?:\.\d+)+)/(?:index\.html)?["' >]}i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "9387a24e3f90504b76385ccb27da815d43f5105b368e1225b88712609b9b602a"
    sha256 arm64_golden_gate: "10d490acfa9a911173db2c4b513fd88d92c664a38a8737b4a3e670d7113e550d"
    sha256 arm64_tahoe:       "0b66b64d1f9a328f9916b089c08fd928320e02f086ba06cdcda8248f072af2c5"
    sha256 arm64_sequoia:     "7b10e60412deef815618281e7bc39f5524ff51feef540701008e6eb1d95fb038"
    sha256 arm64_linux:       "7fb983e797803fecbce7f0471f5147da3757990812e08db9ed606fa86f5aa657"
    sha256 x86_64_linux:      "9817556b61dd3865b2d8010fd2ad98aaf72023eb91612c09c79cc0044f80b38f"
  end

  depends_on "autoconf" => :build
  depends_on "cmake" => :build

  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "bootarchive" do
    on_arm do
      url "https://smlnj.org/dist/working/2026.3/boot.arm64-unix.tgz", using: :nounzip
      sha256 "e782533a44720f7aa88f01f92f5871882fc40a6cd503d38702f6fa0016635bba"
    end
    on_intel do
      url "https://smlnj.org/dist/working/2026.3/boot.amd64-unix.tgz", using: :nounzip
      sha256 "4da5be10150f649c797c8feb643fd10f6e756d2da659dfbeaf6e12c00011a294"
    end
  end

  deny_network_access!

  def install
    odie "Update bootarchive to #{version}!" if build.stable? && resource("bootarchive").version != version
    buildpath.install resource("bootarchive")

    # Building the runtime system causes race conditions when parallel
    # make is enabled
    ENV.deparallelize

    libexec.mkpath
    system "./build.sh", "-install", libexec

    %w[
      sml asdlgen heap2exec ml-antlr ml-build ml-burg ml-makedepend ml-ulex ml-yacc
    ].each do |cmd|
      bin.write_exec_script libexec/"bin/#{cmd}"
    end
  end

  test do
    hello_sml = <<~'SML'
      val () = print "Hello, Homebrew!\n";
      val _ = (
        CM.make "$/smlnj-lib.cm";
        CM.make "$/controls-lib.cm";
        CM.make "$/hash-cons-lib.cm";
        CM.make "$/inet-lib.cm";
        CM.make "$/json-lib.cm";
        CM.make "$/reactive-lib.cm";
        CM.make "$/regexp-lib.cm";
        CM.make "$/sexp-lib.cm";
        CM.make "$/unix-lib.cm";
        CM.make "$/uuid-lib.cm";
        CM.make "$/xml-lib.cm"
      ) handle _ => OS.Process.exit OS.Process.failure
    SML
    output = pipe_output(bin/"sml", hello_sml, 0)
    assert_match "Standard ML of New Jersey [Version #{version}; 64-bit;", output
    assert_match "Hello, Homebrew!", output
  end
end
