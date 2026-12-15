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
    manifest_sha256 "1a4df27ae00f9e4abd1257f4fa5adaf5d1fec52c8aa0d00af3fc8b5493b2bd08"
    sha256 cellar: :any, arm64_golden_gate: "1e2e6eefb57cfb5ce1a89868186155d4b0f4c51b21183f6d1699c20ed4f77a25"
    sha256 cellar: :any, arm64_tahoe:       "14f54c15582f3e3afcac8d535bd433e65d701337c4def8583e8d1638171042a6"
    sha256 cellar: :any, arm64_sequoia:     "adc33800efab7b8633869f2c972475d4f145479ee44f1af173b3f0c8b1b1d289"
    sha256 cellar: :any, arm64_linux:       "88aac2d0b749a7793eb70df1d84138bc5557bfe20814e6dae3da5ec0aa2457f5"
    sha256 cellar: :any, x86_64_linux:      "a0426d2c8fc93f79f9d84be0a1e1d9f26ce54f77afad198c294c558e90848919"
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
