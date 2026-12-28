class Bee < Formula
  desc "Tool for managing database changes"
  homepage "https://github.com/bluesoft/bee"
  url "https://github.com/bluesoft/bee/releases/download/1.122/bee-1.122.zip"
  sha256 "cabf14fccbebaba12de730320e9a1817eeaaffb851f167c0c2b0f5e5a12824d4"
  license "MPL-1.1"

  bottle do
    manifest_sha256 "140fd90d3dc3af7b388c46b5d5bdd378976d7b5b2d919b46e357ad269f8c3b69"
    sha256 cellar: :any_skip_relocation, all: "2f160b2483a682a09defc6f6290324b5a4c8ce706184cfb76be9258c0dd7d435"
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
