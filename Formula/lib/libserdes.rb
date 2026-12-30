class Libserdes < Formula
  desc "Schema ser/deserializer lib for Avro + Confluent Schema Registry"
  homepage "https://github.com/confluentinc/libserdes"
  url "https://github.com/confluentinc/libserdes.git",
      tag:      "v8.4.2",
      revision: "8cf97f7395bf5131d14bacfe896c6a5731b1f0c8"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/confluentinc/libserdes.git", branch: "master"

  bottle do
    manifest_sha256 "f6bbea4e9733e127cb707debe9a625b1a226b43ade2009ff216626e6aca378bf"
    sha256 cellar: :any, arm64_golden_gate: "61ec7fecfd48ba9f7ac9b2f4bf55ec7519973748c68abfeb21d1f09047e9ff8b"
    sha256 cellar: :any, arm64_tahoe:       "960647008feae8990c687b9f65e6b1a136f655cb4fc4463011303c77ba4786af"
    sha256 cellar: :any, arm64_sequoia:     "6e06a1b1861617a216f75112bf7380d6f854ca15a2995be667b8c2c699dfff46"
    sha256 cellar: :any, arm64_linux:       "e95baa196df004aa5f3be3eda2ca7c4d6c5fbc6b92c8e236cfd6c0fdeb7ef46b"
    sha256 cellar: :any, x86_64_linux:      "835a31c2d6f805cbd953f072c58c04f56ef4277223aac7805f5eeddbdecc5576"
  end

  depends_on "avro-c"
  depends_on "jansson"

  uses_from_macos "curl"

  on_macos do
    depends_on "librdkafka"
  end

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}"
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <err.h>
      #include <stddef.h>
      #include <sys/types.h>
      #include <libserdes/serdes.h>

      int main()
      {
        char errstr[512];
        serdes_conf_t *sconf = serdes_conf_new(NULL, 0, NULL);
        serdes_t *serdes = serdes_new(sconf, errstr, sizeof(errstr));
        if (serdes == NULL) {
          errx(1, "constructing serdes: %s", errstr);
        }
        serdes_destroy(serdes);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lserdes", "-o", "test"
    system "./test"
  end
end
