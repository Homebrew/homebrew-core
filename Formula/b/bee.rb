class Bee < Formula
  desc "Tool for managing database changes"
  homepage "https://github.com/bluesoft/bee"
  url "https://github.com/bluesoft/bee/releases/download/1.121/bee-1.121.zip"
  sha256 "a6c63d6e9161c13e5cc873e3d1c77c2b859e201c3b926e048e262afd53ca3918"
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
