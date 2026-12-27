class Genometools < Formula
  desc "Versatile open source genome analysis software"
  homepage "https://genometools.org/"
  # genometools does not have source code on par with their binary dist on their website
  url "https://github.com/genometools/genometools/archive/refs/tags/v1.6.7.tar.gz"
  sha256 "30bca6111dc6f2d3c4bf334419aa31c0a24e5b83db0fb09ab74c6021bb848314"
  license "ISC"
  head "https://github.com/genometools/genometools.git", branch: "master"

  bottle do
    manifest_sha256 "696507263fc0662511bddeaae30ec7efa83a288effd4fa0511d4fa961c161c33"
    sha256 cellar: :any, arm64_golden_gate: "97faf46bd8257ca9ab977b2fcd32bed16972dc3a5ae7cc6c647385df5d154ddc"
    sha256 cellar: :any, arm64_tahoe:       "9236b163b2d2881ebb8710d44f9a686f6dcf5bc7307cc10cede97af9bab2f8fa"
    sha256 cellar: :any, arm64_sequoia:     "9efd744ba122199ca073fa60d4db29aa709f79584528f87df757bd56cac31901"
    sha256 cellar: :any, arm64_linux:       "ce6f290d926b8d8cdf20f26271082dc97f250809ed7d0820a553bbeadbc0a090"
    sha256 cellar: :any, x86_64_linux:      "307ae30b5555e8207cbf88fbcb3a6f7ee84844396e38d9f552452ba9b944a753"
  end

  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "python@3.15" => [:build, :test]
  depends_on "cairo"
  depends_on "glib"
  depends_on "pango"
  depends_on "tre"

  uses_from_macos "bzip2"
  uses_from_macos "expat"
  uses_from_macos "sqlite"

  on_macos do
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "gastown", "libslax", because: "both install `gt` binaries"

  deny_network_access!

  def install
    # Workaround for arm64 linux from char being unsigned.
    # Same root cause as https://github.com/genometools/genometools/issues/311
    ENV.append_to_cflags "-fsigned-char" if OS.linux? && Hardware::CPU.arm?

    # Manually unbundle as useshared=yes requires Lua 5.1 and older SAMtools
    rm_r(Dir["src/external/{bzip2,expat,sqlite,tre,zlib}*"])

    system "make", "install", "prefix=#{prefix}",
                              "ADDITIONAL_SO_DEPS=",
                              "ADDITIONAL_ZLIBS=",
                              "DEPLIBS=-lbz2 -lz -lexpat -ltre -lsqlite3",
                              "LIBBZ2_SRC=",
                              "LIBEXPAT_SRC=",
                              "LIBTRE_SRC=",
                              "OVERRIDELIBS=",
                              "SQLITE3_SRC=",
                              "ZLIB_SRC="

    cd "gtpython" do
      # Use the shared library from this specific version of genometools.
      inreplace "gt/dlload.py",
        "gtlib = CDLL(\"libgenometools\" + soext)",
        "gtlib = CDLL(\"#{lib}/libgenometools\" + soext)"

      system python3, "-m", "pip", "install", *std_pip_args, "."
      system python3, "-m", "unittest", "discover", "tests"
    end
  end

  test do
    system bin/"gt", "-test"
    system python3, "-c", "import gt"
  end
end
