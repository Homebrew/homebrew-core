class Groovysdk < Formula
  desc "SDK for Groovy: a Java-based scripting language"
  homepage "https://www.groovy-lang.org/"
  url "https://groovy.jfrog.io/artifactory/dist-release-local/groovy-zips/apache-groovy-sdk-6.0.1.zip"
  sha256 "5609c45096ca60f336f2ec75be9b7d6fec1a50c2bc01fe07f345c14b0a7e1113"
  license "Apache-2.0"

  livecheck do
    url "https://groovy.apache.org/download.html"
    regex(/href=.*?apache-groovy-sdk[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "5fa6ab91ec3ab8231d7e36453749bc201183941a1e9eb65b5cebad71f2fccb90"
    sha256 cellar: :any_skip_relocation, all: "aa0de9f8f2b0f16944e3dcdc861fe5f1af6d89d5f1970f28960a317ab0bf9970"
  end

  depends_on "openjdk"

  conflicts_with "groovy", because: "both install the same binaries"

  allow_network_access! :test

  def install
    # We don't need Windows' files.
    rm(Dir["bin/*.bat"])

    bin.install Dir["bin/*"]
    libexec.install "conf", "lib", "src", "doc"
    bin.env_script_all_files libexec/"bin",
                             GROOVY_HOME: libexec,
                             JAVA_HOME:   "${JAVA_HOME:-#{formula_opt_prefix("openjdk")}}"
  end

  test do
    system bin/"grape", "install", "org.activiti", "activiti-engine", "5.16.4"
  end
end
