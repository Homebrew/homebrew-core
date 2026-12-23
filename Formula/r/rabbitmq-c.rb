class RabbitmqC < Formula
  desc "C AMQP client library for RabbitMQ"
  homepage "https://github.com/alanxz/rabbitmq-c"
  url "https://github.com/alanxz/rabbitmq-c/archive/refs/tags/v0.18.2.tar.gz"
  sha256 "eacc03355e911d7b03fbc7ba34a33ea8c7d7f416511cb25d580d6a0a7dcd058b"
  license "MIT"
  compatibility_version 1
  head "https://github.com/alanxz/rabbitmq-c.git", branch: "master"

  bottle do
    manifest_sha256 "0cdf3207c507d1edc886a02db5640f6f0b45c0f09027ad6039112b20c6e512d4"
    sha256 cellar: :any, arm64_golden_gate: "9a1c92dedf4251cf3a33aeae281256d95e6ca6a0b4390a2a656b0d91c288a504"
    sha256 cellar: :any, arm64_tahoe:       "81432a11442fb55dffed5e0436881ba6bf00b0f78db439b8efd7891c7deee05d"
    sha256 cellar: :any, arm64_sequoia:     "e9e2dd2db48324055989858746c07b073402388f6ed0a689365a9726f98b41aa"
    sha256 cellar: :any, arm64_linux:       "e69dd066cb4f276173359ee77eb176516e4ac1932ca2b83743047fc92aaf0836"
    sha256 cellar: :any, x86_64_linux:      "9c5d1e0b7da5ded16d35e099c5c785bca96677da32f9b57bdad490f2562137e1"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "xmlto" => :build
  depends_on "openssl@4"
  depends_on "popt"

  deny_network_access!

  def install
    ENV["XML_CATALOG_FILES"] = etc/"xml/catalog"
    system "cmake", "-S", ".", "-B", "build",
                    "-DBUILD_API_DOCS=OFF",
                    "-DBUILD_EXAMPLES=OFF",
                    "-DBUILD_TESTS=OFF",
                    "-DBUILD_TOOLS=ON",
                    "-DBUILD_TOOLS_DOCS=ON",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"amqp-get", "--help"
  end
end
