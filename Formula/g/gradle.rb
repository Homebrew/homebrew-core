class Gradle < Formula
  desc "Open-source build automation tool based on the Groovy and Kotlin DSL"
  homepage "https://www.gradle.org/"
  url "https://services.gradle.org/distributions/gradle-9.9.4-all.zip"
  sha256 "69da9326e9172e435e986b750a438985ebd0b5ba2b908150f4e04b3be18f15d1"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url "https://gradle.org/releases/"
    regex(/href=.*?gradle[._-]v?(\d+(?:\.\d+)+)-all\.(?:zip|t)/i)
  end

  bottle do
    manifest_sha256 "e5b4ca1e7264f8f91a70f5250828861cf29bc6c1c5bb718eaafc465bc74bffc4"
    sha256 cellar: :any_skip_relocation, all: "2e2cb0f135f337ec71b687724050615224896038857fccf890fd7b5b3faf297d"
  end

  depends_on "gradle-completion"
  depends_on "openjdk"

  allow_network_access! :test

  def install
    rm(Dir["bin/*.bat"])
    libexec.install %w[bin lib src] # excluding 300MB+ of docs
    env = Language::Java.overridable_java_home_env
    (bin/"gradle").write_env_script libexec/"bin/gradle", env
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gradle --version")

    (testpath/"settings.gradle").write ""
    (testpath/"build.gradle").write <<~GRADLE
      println "gradle works!"
    GRADLE
    gradle_output = shell_output("#{bin}/gradle build --no-daemon")
    assert_includes gradle_output, "gradle works!"
  end
end
