class Jose < Formula
  desc "C-language implementation of Javascript Object Signing and Encryption"
  homepage "https://github.com/latchset/jose"
  url "https://github.com/latchset/jose/releases/download/v16/jose-16.tar.xz"
  sha256 "fb05fb52c2d5fb06fba75bac95d75a7da90b28099fe3193fddbd2f9e0f63820c"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "0c83dfb92c3f1bdd1ec1aa2a8a294f270a68d0df1485553802d3c250fe03a2ac"
    sha256 cellar: :any, arm64_golden_gate: "41a696b35ad309b15e31ffc94bd5de29a240d4eb9a7f7d8b1e2c3becf2dc7477"
    sha256 cellar: :any, arm64_tahoe:       "b812472e51567402ee87bff4e3b5fc2bc608f26d81330adef7ef02346cb6c1b2"
    sha256 cellar: :any, arm64_sequoia:     "399e1a53ede1e589edd0b6b0e895aee84b8bbea5aae3c0e9f8603df2433d11ea"
    sha256 cellar: :any, arm64_linux:       "476004aef80efbe7c6e4f61265852955b99b50bf5b0ccc362f91d1fee7d2d421"
    sha256 cellar: :any, x86_64_linux:      "314d4e4fc01d4a5feea1e477c6106d51bc85a17388828e314e3ff68be21a97b3"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "jansson"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    system bin/"jose", "jwk", "gen", "-i", '{"alg": "A128GCM"}', "-o", "oct.jwk"
    system bin/"jose", "jwk", "gen", "-i", '{"alg": "RSA1_5"}', "-o", "rsa.jwk"
    system bin/"jose", "jwk", "pub", "-i", "rsa.jwk", "-o", "rsa.pub.jwk"
    system "echo hi | #{bin}/jose jwe enc -I - -k rsa.pub.jwk -o msg.jwe"
    output = shell_output("#{bin}/jose jwe dec -i msg.jwe -k rsa.jwk 2>&1")
    assert_equal "hi", output.chomp
    output = shell_output("#{bin}/jose jwe dec -i msg.jwe -k oct.jwk 2>&1", 1)
    assert_equal "Unwrapping failed!", output.chomp
  end
end
