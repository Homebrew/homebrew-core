class H2 < Formula
  desc "Java SQL database"
  homepage "https://www.h2database.com/"
  url "https://github.com/h2database/h2database/releases/download/version-2.6.260/h2-2.6.260.jar"
  sha256 "f56d88d44918981255857ae400f0df7f81cc4b085dd93b0aedccd76f76b9dbc7"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "9b1695a51df69db8e2a2a200e2f74a5a575363cca977ce811e070a4d8ebd341b"
    sha256 cellar: :any_skip_relocation, all: "0c0bc3be554cc824cf2cbb5cefb323481a2ab2e54b652c8e49d44e4dda57e502"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    (libexec/"bin").install "h2-#{version}.jar"

    java_home = Language::Java.overridable_java_home_env[:JAVA_HOME]
    # https://github.com/h2database/h2database/blob/master/h2/src/installer/h2.sh
    (bin/"h2").write <<~SH
      #!/bin/sh
      export JAVA_HOME="#{java_home}"
      exec "${JAVA_HOME}/bin/java" -cp "#{libexec}/bin/h2-#{version}.jar:$H2DRIVERS:$CLASSPATH" org.h2.tools.Console "$@"
    SH
  end

  service do
    run [opt_bin/"h2", "-tcp", "-web", "-pg"]
    keep_alive false
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match "Usage: java org.h2.tools.GUIConsole", shell_output("#{bin}/h2 -help 2>&1")
  end
end
