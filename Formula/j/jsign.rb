class Jsign < Formula
  desc "Tool for signing Windows executable files, installers and scripts"
  homepage "https://ebourg.github.io/jsign/"
  url "https://github.com/ebourg/jsign/archive/refs/tags/7.7.tar.gz"
  sha256 "dcab1bde37d95490a3fa46bdc5f237c072edf15c5b10550fbd7077a22830ed3a"
  license "Apache-2.0"
  head "https://github.com/ebourg/jsign.git", branch: "master"

  bottle do
    manifest_sha256 "dea1b964dbeb6eb77e55e2e495c62b83bba5efd2cd896d4a7bdc3cdc1e796429"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32ff3dd92b2bf27c682d76348feef09f76c4706980979c1a3e96bf932477e684"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32ff3dd92b2bf27c682d76348feef09f76c4706980979c1a3e96bf932477e684"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32ff3dd92b2bf27c682d76348feef09f76c4706980979c1a3e96bf932477e684"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "96b65e039a21d3195a036c9db3429824167707520302c5adf090d411e13af05c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "96b65e039a21d3195a036c9db3429824167707520302c5adf090d411e13af05c"
  end

  depends_on "maven" => :build
  depends_on "openjdk@21" # The build fails with more recent JDKs

  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home("21")
    system "mvn", "--batch-mode", "package",
                  "--projects", "jsign-core,jsign-cli,jsign-ant,jsign",
                  "--also-make",
                  "-DskipTests",
                  "-Djdeb.skip",
                  "-Dmaven.javadoc.skip"

    # Fetch the version from the pom (required to build from HEAD)
    require "rexml/document"
    pom = REXML::Document.new(File.new("pom.xml"))
    version = REXML::XPath.first(pom, "string(/pom:project/pom:version)", "pom" => "http://maven.apache.org/POM/4.0.0")

    libexec.install "jsign/target/jsign-#{version}.jar"
    args = %w[
      -Djava.net.useSystemProxies=true
      -Dbasename=jsign
      -Dlog4j2.loggerContextFactory=net.jsign.log4j.simple.SimpleLoggerContextFactory
    ]
    bin.write_jar_script libexec/"jsign-#{version}.jar", "jsign", args.join(" "), java_version: "21"
    bash_completion.install "jsign/src/deb/data/usr/share/bash-completion/completions/jsign"
    man1.install "jsign/src/deb/data/usr/share/man/man1/jsign.1"
  end

  test do
    stable.stage testpath
    res = "jsign-core/src/test/resources"

    system bin/"jsign", "--keystore", "#{res}/keystores/keystore.p12",
                           "--storepass", "password",
                           "#{res}/wineyes.exe"

    system bin/"jsign", "--keystore", "#{res}/keystores/keystore.jks",
                           "--storepass", "password",
                           "#{res}/minimal.msi"

    system bin/"jsign", "--keyfile", "#{res}/keystores/privatekey.pvk",
                           "--certfile", "#{res}/keystores/jsign-test-certificate-full-chain.spc",
                           "--storepass", "password",
                           "#{res}/hello-world.vbs"
  end
end
