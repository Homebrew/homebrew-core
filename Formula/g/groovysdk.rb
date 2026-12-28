class Groovysdk < Formula
  desc "SDK for Groovy: a Java-based scripting language"
  homepage "https://www.groovy-lang.org/"
  url "https://groovy.jfrog.io/artifactory/dist-release-local/groovy-zips/apache-groovy-sdk-6.0.2.zip"
  sha256 "260154237141e2da0d7dab686121fa31d5cce60588e1a5454a0bbba581eb0568"
  license "Apache-2.0"

  livecheck do
    url "https://groovy.apache.org/download.html"
    regex(/href=.*?apache-groovy-sdk[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  bottle do
    manifest_sha256 "ae2f455d05cf78e82db98cd467c33aa6350407a01b08a726dab46869f26312d6"
    sha256 cellar: :any_skip_relocation, all: "9fb34f70fde46812b5ce1b771c99ce7735db256e6745bac5b85507e299a53d63"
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
