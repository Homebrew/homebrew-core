class Spot < Formula
  desc "Platform for LTL and ω-automata manipulation"
  homepage "https://spot.lre.epita.fr"
  url "https://www.lrde.epita.fr/dload/spot/spot-2.17.2.tar.gz"
  sha256 "56daf3f719202de1fdfe36404657ea51f5c5b535996e7f0c047682ab1849a123"
  license "GPL-3.0-or-later"

  livecheck do
    url "https://www.lrde.epita.fr/dload/spot/"
    regex(/href=.*?spot[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "b839e5ef0c2df7a2e343d594d7fe7a4deee23445ab2b807884d7a00ce8997925"
    sha256 cellar: :any, arm64_golden_gate: "409252f2848e5e8be3cb83225d98cb38fa055eefcdb886a9db6c2ebe4e75a9dc"
    sha256 cellar: :any, arm64_tahoe:       "631fe3942d1e847d320c9d3d5609f8bda8a842fe7db9057cbb18605cff89d8f8"
    sha256 cellar: :any, arm64_sequoia:     "c648d8c1fbba1ca30a9309a04f82bf89689c9e1ff689e285ab3267655186c187"
    sha256 cellar: :any, arm64_linux:       "fb635c6589511c3b535d018b78d706921baf53cb8fef25d910b48ea8c967c845"
    sha256 cellar: :any, x86_64_linux:      "1cb1f01bf4e96af52834567e41ccdf0ee8d8a3c79841564869ea6e21b7ae49ac"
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
