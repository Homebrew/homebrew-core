class DitaOt < Formula
  desc "DITA Open Toolkit is an implementation of the OASIS DITA specification"
  homepage "https://www.dita-ot.org/"
  url "https://github.com/dita-ot/dita-ot/releases/download/4.4.2/dita-ot-4.4.2.zip"
  sha256 "9b2b2a1d883cf25eb690eb7fa2386d37c04ce4fd55f606dd853660c45d18c3a3"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "74a209d536a5ad78a83cc8ed8fd299b1b6d7223ea12472e3b6fe9b5b1663c8dd"
    sha256 cellar: :any_skip_relocation, all: "2076ab664f3e13559d159294c268578a5f08bc019f0c006d44e17da6b6953e22"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    rm(Dir["bin/*.bat", "config/env.bat", "startcmd.*"])
    libexec.install Dir["*"]
    (bin/"dita").write_env_script libexec/"bin/dita", JAVA_HOME: formula_opt_prefix("openjdk")

    # Build an `:all` bottle by removing doc file.
    rm libexec/"docsrc/topics/installing-via-homebrew.dita"
  end

  test do
    system bin/"dita", "--input=#{libexec}/docsrc/site.ditamap",
                       "--format=html5",
                       "--output=#{testpath}/out"
    assert_path_exists testpath/"out/index.html"
  end
end
