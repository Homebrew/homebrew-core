class Bee < Formula
  desc "Tool for managing database changes"
  homepage "https://github.com/bluesoft/bee"
  url "https://github.com/bluesoft/bee/releases/download/1.122/bee-1.122.zip"
  sha256 "cabf14fccbebaba12de730320e9a1817eeaaffb851f167c0c2b0f5e5a12824d4"
  license "MPL-1.1"

  bottle do
    manifest_sha256 "b3f7c6313be7ee0a7281d79c4677769b9f94ea4061ef62703c65ffc664d9b555"
    sha256 cellar: :any_skip_relocation, all: "8dc06b278b204fe03c050bc259682621621ed5cd238a81de95da3af206ee68b1"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    rm_r(Dir["bin/*.bat"])
    libexec.install Dir["*"]
    (bin/"bee").write_env_script libexec/"bin/bee", Language::Java.java_home_env
  end

  test do
    (testpath/"bee.properties").write <<~EOS
      test-database.driver=com.mysql.jdbc.Driver
      test-database.url=jdbc:mysql://127.0.0.1/test-database
      test-database.user=root
      test-database.password=
    EOS
    (testpath/"bee").mkpath
    system bin/"bee", "-d", testpath/"bee", "dbchange:create", "new-file"
  end
end
