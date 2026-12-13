class Brpc < Formula
  desc "Better RPC framework"
  homepage "https://brpc.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=brpc/1.18.0/apache-brpc-1.18.0-src.tar.gz"
  mirror "https://archive.apache.org/dist/brpc/1.18.0/apache-brpc-1.18.0-src.tar.gz"
  sha256 "26497bb50a8e06c8ffe24f37325431b1ca72fffd447de6fa3eb0002db79c978a"
  license "Apache-2.0"
  revision 2
  head "https://github.com/apache/brpc.git", branch: "master"

  bottle do
    manifest_sha256 "1556b116d73ed9d903ad922a3e34c1aaef79ee6429d45ebc90d32ed11579e6e0"
    sha256 cellar: :any, arm64_golden_gate: "c8922fe4105c392c00155b4d8fe690f0af2ddf1d5d6b982bff787037fc70349d"
    sha256 cellar: :any, arm64_tahoe:       "28c262be98408303b1d31d09bb1e8c677049ce9e51f00e64ca447cc4ab0d7acc"
    sha256 cellar: :any, arm64_sequoia:     "56ee8b080ef0032dbf2c1e4d369ba52d676097d69cab45c25beb3271a9efe5d7"
    sha256               arm64_linux:       "ffc6f13129dd701b6b9c91d55c70145acddc392acf6229ca24a17d3ae488e916"
    sha256               x86_64_linux:      "4864fa194cfd992d74254677f5effa7471c1fd265926d7935b39a8d69caadadc"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test
  depends_on "abseil"
  depends_on "gflags"
  depends_on "leveldb"
  depends_on "openssl@4"
  depends_on "protobuf"

  # Apply open PR to support Protobuf 37+
  patch do
    url "https://github.com/apache/brpc/commit/09e18a276e15bf869e52d035a297033458a86126.patch?full_index=1"
    sha256 "4286fb0ce2fc2b76e5cc698484c533d8956320cfcd20358d81777509ebf50eb5"
    type :unofficial
    resolves "https://github.com/apache/brpc/pull/3801"
  end

  # Apply OpenSSL 4 fix from https://github.com/apache/brpc/pull/3616
  patch :DATA

  allow_network_access! :test

  def install
    openssl_prefix = dep("openssl").opt_prefix
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DBUILD_UNIT_TESTS=OFF
      -DDOWNLOAD_GTEST=OFF
      -DWITH_DEBUG_SYMBOLS=OFF
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5
      -DOPENSSL_ROOT_DIR=#{openssl_prefix}
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>

      #include <brpc/channel.h>
      #include <brpc/controller.h>
      #include <butil/logging.h>

      int main() {
        brpc::Channel channel;
        brpc::ChannelOptions options;
        options.protocol = "http";
        options.timeout_ms = 1000;
        if (channel.Init("https://brew.sh/", &options) != 0) {
          LOG(ERROR) << "Failed to initialize channel";
          return 1;
        }
        brpc::Controller cntl;
        cntl.http_request().uri() = "https://brew.sh/";
        channel.CallMethod(nullptr, &cntl, nullptr, nullptr, nullptr);
        if (cntl.Failed()) {
          LOG(ERROR) << cntl.ErrorText();
          return 1;
        }
        std::cout << cntl.http_response().status_code();
        return 0;
      }
    CPP

    protobuf = Formula["protobuf"]
    flags = %W[
      -I#{include}
      -I#{protobuf.opt_include}
      -L#{lib}
      -L#{protobuf.opt_lib}
      -lbrpc
      -lprotobuf
    ]
    # Work around for undefined reference to symbol
    # '_ZN4absl12lts_2024072212log_internal21CheckOpMessageBuilder7ForVar2Ev'
    flags += shell_output("pkgconf --libs absl_log_internal_check_op").chomp.split

    system ENV.cxx, "-std=gnu++17", "test.cpp", "-o", "test", *flags
    assert_equal "200", shell_output("./test")
  end
end

__END__
diff --git a/src/brpc/details/ssl_helper.cpp b/src/brpc/details/ssl_helper.cpp
index 1673db1d87..25ee4c6a83 100644
--- a/src/brpc/details/ssl_helper.cpp
+++ b/src/brpc/details/ssl_helper.cpp
@@ -287,10 +287,10 @@ void ExtractHostnames(X509* x, std::vector<std::string>* hostnames) {
 #endif // SSL_CTRL_SET_TLSEXT_HOSTNAME 
 
     int i = -1;
-    X509_NAME* xname = X509_get_subject_name(x);
+    auto* xname = X509_get_subject_name(x);
     while ((i = X509_NAME_get_index_by_NID(xname, NID_commonName, i)) != -1) {
         char* str = nullptr;
-        X509_NAME_ENTRY* entry = X509_NAME_get_entry(xname, i);
+        auto* entry = X509_NAME_get_entry(xname, i);
         const int len = ASN1_STRING_to_UTF8((unsigned char**)&str, 
                                             X509_NAME_ENTRY_get_data(entry));
         if (len >= 0) {
