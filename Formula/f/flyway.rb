class Flyway < Formula
  desc "Database version control to control migrations"
  homepage "https://www.red-gate.com/products/flyway/community/"
  url "https://github.com/flyway/flyway/releases/download/flyway-13.15.0/flyway-commandline-13.15.0.tar.gz"
  sha256 "6c16eec30fcc9b1f9f18b215d25ef6f8f58e0d1c057eae40d7196933c7480992"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9c32da374942f74ca3ff35814a52f912f71627141e271f14f956f44a18fb5130"
    sha256 cellar: :any_skip_relocation, all: "51c9c9c80cd1b443afc7b2986f4fc6fb0adc7009e878c4becd748ccfe14eaab7"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    rm Dir["*.cmd"]
    chmod "g+x", "flyway"
    libexec.install Dir["*"]
    (bin/"flyway").write_env_script libexec/"flyway", Language::Java.overridable_java_home_env
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flyway --version")

    assert_match "Successfully validated 0 migrations",
      shell_output("#{bin}/flyway -url=jdbc:h2:mem:flywaydb validate")
  end
end
