class Jags < Formula
  desc "Just Another Gibbs Sampler for Bayesian MCMC simulation"
  homepage "https://mcmc-jags.sourceforge.io"
  url "https://downloads.sourceforge.net/project/mcmc-jags/JAGS/5.x/Source/JAGS-5.0.3.tar.gz"
  sha256 "008af6ef47bc0e4407fc038f25f77dcb8c2fc561f93cd566f0a7411eab5f00a2"
  license "GPL-2.0-only"

  livecheck do
    url :stable
    regex(%r{url=.*?/JAGS[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "10b6c5e61cf74bc55513291f810f661bc3d5892d111a8f95de0e0cfd002189e2"
    sha256 cellar: :any, arm64_golden_gate: "9092c6714700f6238a7badd8749cf4761711a5eb3afb5fad60b3208215d4c539"
    sha256 cellar: :any, arm64_tahoe:       "7bca1d966617b3cab8837b65668b20fda1d2f78eadaf6ec488ac40f8b9810db2"
    sha256 cellar: :any, arm64_sequoia:     "7915d60842612b5ce718c1431f64fb881bcb289f4ef9336fdff8fa9e3e2f67ec"
    sha256 cellar: :any, arm64_linux:       "4dea572fee8026df9f7b1849408f637054b94e1352b6fd71ef096009eefcbf8a"
    sha256 cellar: :any, x86_64_linux:      "795742bf1ef162043f20fdd79531788acba0cbf0109fa339e5be4915e4303770"
  end

  depends_on "pkgconf" => :build
  depends_on "gcc"
  depends_on "openblas"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"model.bug").write <<~EOS
      data {
        obs <- 1
      }
      model {
        parameter ~ dunif(0,1)
        obs ~ dbern(parameter)
      }
    EOS
    (testpath/"script").write <<~EOS
      model in model.bug
      compile
      initialize
      monitor parameter
      update 100
      coda *
    EOS
    system bin/"jags", "script"
  end
end
