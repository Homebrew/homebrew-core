class Spot < Formula
  desc "Platform for LTL and ω-automata manipulation"
  homepage "https://spot.lre.epita.fr"
  url "https://www.lrde.epita.fr/dload/spot/spot-2.17.3.tar.gz"
  sha256 "e8e13f8b7189a3f6a024a6f5cd42f07d7b6b2bea0e048dc0ac5110361ceb5cad"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://www.lrde.epita.fr/dload/spot/"
    regex(/href=.*?spot[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "45a9be7b1908ec0b261763c024167f17777801d5f72a02e678f837094eee802b"
    sha256 cellar: :any, arm64_golden_gate: "d447c33dedb308d2b5805348ea7786949c38b6d7e57e6ea3bda9941186e5ab96"
    sha256 cellar: :any, arm64_tahoe:       "6e32afab7ba9b75a46e8878347e58c5b998a03c87ab110ec5b531715221b6b36"
    sha256 cellar: :any, arm64_sequoia:     "a16c5793f7821ba23d9423116e6d9a009eccb2fd18bab8b2bce9457ff70e4b68"
    sha256 cellar: :any, arm64_linux:       "5fec5062397f10d0cee3c867eea253cdcbe096ec97668f8a5421a615ca0363eb"
    sha256 cellar: :any, x86_64_linux:      "217a14f94091d1e9d46230a30b330aa7ff8c3c2de97e1858c69f85875851d37f"
  end

  # Use Homebrew Python for C headers
  depends_on "python@3.15" => :build

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    randltl_output = pipe_output("#{bin}/randltl -n20 a b c d", "")
    assert_match "Xb R ((Gb R c) W d)", randltl_output

    ltlcross_output = pipe_output("#{bin}/ltlcross '#{bin}/ltl2tgba -H -D %f >%O' " \
                                  "'#{bin}/ltl2tgba -s %f >%O' '#{bin}/ltl2tgba -DP %f >%O' 2>&1", randltl_output)
    assert_match "No problem detected", ltlcross_output
  end
end
