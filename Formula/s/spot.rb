class Spot < Formula
  desc "Platform for LTL and ω-automata manipulation"
  homepage "https://spot.lre.epita.fr"
  url "https://www.lrde.epita.fr/dload/spot/spot-2.17.1.tar.gz"
  sha256 "d85c5938070beae1d66bea096e6299e30a8230a53bfed0dcca36b3c479f17751"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://www.lrde.epita.fr/dload/spot/"
    regex(/href=.*?spot[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "75fc4e5f5a890b23838cb70adaad297edb2f2004dca2aa46983de7c79e9c2672"
    sha256 cellar: :any, arm64_golden_gate: "12488c016a38a6578e7b42bc0b7d479fbeff46d1f9092eef494833e29bd1cf7f"
    sha256 cellar: :any, arm64_tahoe:       "70b859298c8ad9911a7565db98c9926f8c5f1c6f3138153fc6ff6482b16ee32d"
    sha256 cellar: :any, arm64_sequoia:     "c7953d8b0d47ab1879ec612efd2381d91986b9fd8e1ffc43c72d9033854dd91e"
    sha256 cellar: :any, arm64_linux:       "aa85d536d7259ca41aa68daa99781104e6360c438bcca46441de0713dcd6eece"
    sha256 cellar: :any, x86_64_linux:      "01963a708fc2a7293d36914650d1677365ac08ce6114b2a79140934bebe07715"
  end

  # Use Homebrew Python for C headers
  depends_on "python@3.15" => :build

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
