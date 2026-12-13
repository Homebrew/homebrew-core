class Bbtools < Formula
  desc "Brian Bushnell's tools for manipulating reads"
  homepage "https://bbmap.org/"
  url "https://downloads.sourceforge.net/bbmap/BBMap_40.07.tar.gz"
  sha256 "826b65ae795d7fdc35b5fd87efd2f01156709f50a9136a7ffd1878ca000ee963"
  license "BSD-3-Clause"

  # Check for the patched versions
  livecheck do
    url "https://sourceforge.net/projects/bbmap/files/"
    regex(/BBMap[._-]v?(\d+(?:\.\d+)+\w?)/i)
  end

  bottle do
    manifest_sha256 "b754ecebddef51d1b9457680fec6d0691aa972916d0d3e10e72a067d3db9e6ad"
    sha256 cellar: :any, arm64_golden_gate: "f4c457626b1b901efc3b6e5ca974f87a44b6940f95f68763fe5fcae04da27af3"
    sha256 cellar: :any, arm64_tahoe:       "5d350b2fd88eb8a27dba86020bd41d8eb23de8cd8eadf4e0b7b116abe2ed642f"
    sha256 cellar: :any, arm64_sequoia:     "511a7dc7324731e85051812b7d1fb3ea2b4ca98d139102242316eab1887d94a6"
    sha256 cellar: :any, arm64_linux:       "a1abbf7db16087030f6554c4688db87edcc66dad074cd9556a4bda80b39b0019"
    sha256 cellar: :any, x86_64_linux:      "fcb1aabbbaa0aa807ef69c3c2c60cd40b2f7ca3ea8a2d9718e69bc5649a70250"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    cd "jni" do
      rm Dir["libbbtoolsjni.*", "*.o"]
      system "make", "-f", OS.mac? ? "makefile.osx" : "makefile.linux"
    end
    libexec.install %w[bbtools.jar jni resources]
    libexec.install Dir["*.sh"]
    bin.install Dir[libexec/"*.sh"]
    bin.env_script_all_files(libexec, Language::Java.overridable_java_home_env)
    doc.install Dir["docs/*"]
  end

  test do
    res = libexec/"resources"
    args = %W[in=#{res}/sample1.fq.gz
              in2=#{res}/sample2.fq.gz
              out=R1.fastq.gz
              out2=R2.fastq.gz
              ref=#{res}/phix174_ill.ref.fa.gz
              k=31
              hdist=1]

    system bin/"bbduk.sh", *args
    assert_match "bbushnell@lbl.gov", shell_output("#{bin}/bbmap.sh")
    assert_match "maqb", shell_output("#{bin}/bbmap.sh --help 2>&1")
    assert_match "minkmerhits", shell_output("#{bin}/bbduk.sh --help 2>&1")
  end
end
