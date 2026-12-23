class Smlnj < Formula
  desc "Compiler and programming system for Standard ML"
  homepage "https://www.smlnj.org/"
  url "https://smlnj.org/dist/working/2026.4/smlnj-arm64-unix-2026.4.tgz"
  sha256 "7acaf428958636c5f825cf77dde3bbc178fa32fde61c7f3e407ba5dbbaf9b8cd"
  license "BSD-3-Clause"
  head "https://github.com/smlnj/smlnj.git", branch: "main"

  livecheck do
    url :homepage
    regex(%r{href=["']?[^"' >]*dist/working/v?(\d+(?:\.\d+)+)/(?:index\.html)?["' >]}i)
  end

  bottle do
    manifest_sha256 "5b232e6e3de297de641131398bb4caa59c0bd14456749656920525be8fbdbc27"
    sha256 arm64_golden_gate: "cf3a59422495ef1f167a783f88bb424b2525e68907490e6eff119840987b1021"
    sha256 arm64_tahoe:       "e9c261ccc2ce0b54e243890f0fbfcb8963d8fae31617ea52f21bd9444687bb94"
    sha256 arm64_sequoia:     "4c30ec577010ca4c324e911ae6b99fa4bec329e6dc13b1c60f1d50d33314eb03"
    sha256 arm64_linux:       "d215f7dd4b3a304f12e188346714a477dfc3b6f5371c627db1bf1e9ec38f0006"
    sha256 x86_64_linux:      "7904d4768976860214435b925610920900e5787665ce569e5ce6ab56d3f4ab63"
  end

  depends_on "autoconf" => :build
  depends_on "cmake" => :build

  uses_from_macos "python" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "bootarchive" do
    on_arm do
      url "https://smlnj.org/dist/working/2026.4/boot.arm64-unix.tgz", using: :nounzip
      sha256 "c6de8a2f375fe28d177c191d8116096ee2586f204916b3f97e44265cac189656"
    end
    on_intel do
      url "https://smlnj.org/dist/working/2026.4/boot.amd64-unix.tgz", using: :nounzip
      sha256 "3b11da28b0afb27613fd114a37127857b8b56cbfba238fdeb54c448a7d1860c5"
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
