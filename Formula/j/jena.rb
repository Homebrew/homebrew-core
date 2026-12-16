class Jena < Formula
  desc "Framework for building semantic web and linked data apps"
  homepage "https://jena.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=jena/binaries/apache-jena-6.4.0.tar.gz"
  mirror "https://archive.apache.org/dist/jena/binaries/apache-jena-6.4.0.tar.gz"
  sha256 "940c007486a5ce085ab197f5b7268c7e55a4d091d7ff106502a5ea05dd5b6f92"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "7f81222b69d283091a76208919bba75b92a1c7bd4e109de8153029b47d836855"
    sha256 cellar: :any_skip_relocation, all: "53e75f2a27d3fd4f53c2157bd9965e1499f98e3f6064f25bbdbfd54cad764d18"
  end

  depends_on "openjdk"

  conflicts_with "pwntools", because: "both install `update` binaries"
  conflicts_with "samba", because: "both install `tdbbackup` binaries"
  conflicts_with "tdb", because: "both install `tdbbackup`, `tdbdump` binaries"

  deny_network_access!

  def install
    env = {
      JAVA_HOME: formula_opt_prefix("openjdk"),
      JENA_HOME: libexec,
    }

    rm_r("bat") # Remove Windows scripts

    libexec.install Dir["*"]
    Pathname.glob("#{libexec}/bin/*") do |file|
      next if file.directory?

      basename = file.basename
      next if basename.to_s == "service"

      (bin/basename).write_env_script file, env
    end
  end

  test do
    system bin/"sparql", "--version"
  end
end
