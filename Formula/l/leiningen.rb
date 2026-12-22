class Leiningen < Formula
  desc "Build tool for Clojure"
  homepage "https://codeberg.org/leiningen/leiningen"
  url "https://github.com/technomancy/leiningen/archive/refs/tags/2.13.1.tar.gz"
  sha256 "28bd0f099ad7e155c6f2880b118fbab591fa43baf0baff862bd402249825d88b"
  license "EPL-1.0"
  compatibility_version 1
  head "https://github.com/technomancy/leiningen.git", branch: "main"

  bottle do
    manifest_sha256 "8000317276d4a0e9f589162babfd11aadc863abfd20292ea0c2218744f2ed267"
    sha256 cellar: :any_skip_relocation, all: "fdaa310cd6906415154f38eb75600cc82061506041e9bc388f809c40f1a7d9c4"
  end

  depends_on "openjdk"

  resource "jar" do
    url "https://github.com/technomancy/leiningen/releases/download/2.13.1/leiningen-2.13.1-standalone.jar"
    sha256 "2e4c36cbaef717d0fa589a1f95e4c526a1cb6c35b48dc92e6dbb30d6f8595b5c"

    livecheck do
      formula :parent
    end
  end

  allow_network_access! :test

  def install
    odie "jar resource needs to be updated" if build.stable? && version != resource("jar").version

    libexec.install resource("jar")
    jar = "leiningen-#{version}-standalone.jar"

    # bin/lein autoinstalls and autoupdates, which doesn't work too well for us
    inreplace "bin/lein-pkg" do |s|
      s.change_make_var! "LEIN_JAR", libexec/jar
    end

    (libexec/"bin").install "bin/lein-pkg" => "lein"
    (libexec/"bin/lein").chmod 0755

    # Leiningen resolves the JVM from JAVA_CMD, not JAVA_HOME; derive it so JAVA_HOME is respected
    # Issue ref: https://codeberg.org/leiningen/leiningen/issues/112
    java_home = Language::Java.java_home
    (bin/"lein").write_env_script libexec/"bin/lein",
      JAVA_HOME: "${JAVA_HOME:-#{java_home}}",
      JAVA_CMD:  "${JAVA_CMD:-${JAVA_HOME:-#{java_home}}/bin/java}"

    bash_completion.install "bash_completion.bash" => "lein"
    zsh_completion.install "zsh_completion.zsh" => "_lein"
  end

  def caveats
    <<~EOS
      Dependencies will be installed to:
        $HOME/.m2/repository
      To play around with Clojure run `lein repl` or `lein help`.
    EOS
  end

  test do
    (testpath/"project.clj").write <<~CLOJURE
      (defproject brew-test "1.0"
        :dependencies [[org.clojure/clojure "1.10.3"]])
    CLOJURE

    (testpath/"src/brew_test/core.clj").write <<~CLOJURE
      (ns brew-test.core)
      (defn adds-two
        "I add two to a number"
        [x]
        (+ x 2))
    CLOJURE

    (testpath/"test/brew_test/core_test.clj").write <<~CLOJURE
      (ns brew-test.core-test
        (:require [clojure.test :refer :all]
                  [brew-test.core :as t]))
      (deftest canary-test
        (testing "adds-two yields 4 for input of 2"
          (is (= 4 (t/adds-two 2)))))
    CLOJURE

    system bin/"lein", "test"
  end
end
