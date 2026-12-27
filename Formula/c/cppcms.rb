class Cppcms < Formula
  include Language::Python::Shebang

  desc "Free High Performance Web Development Framework"
  homepage "http://cppcms.com/wikipp/en/page/main"
  url "https://github.com/artyom-beilis/cppcms/archive/refs/tags/v2.0.3.tar.gz"
  sha256 "ac5813db4b4adf88413d7703224d40af181e760302ce10f2758bf03f461d6286"
  license "MIT"

  bottle do
    manifest_sha256 "d5c734a887b61e9024058ece729a1b4ee96c3ed6cf9d218bad6c501a3a4b21e1"
    sha256 cellar: :any, arm64_golden_gate: "df2d4cc6aa0e93db253e40a143f3bca99829fdf2e3987c06f36d4d1789f3631e"
    sha256 cellar: :any, arm64_tahoe:       "5164c0ea43ee6a6f15a626096dd2c8dbb528a8db785c6a33159216f990cdff90"
    sha256 cellar: :any, arm64_sequoia:     "de105c378dd003f64f0ff7133e518623551f7c8851e197dcb5e12c73c1b95105"
    sha256 cellar: :any, arm64_linux:       "722c11ec09a0fb01fff7a286296b01f985116ae5825c6a6445d8836f75372f30"
    sha256 cellar: :any, x86_64_linux:      "77e18e9a8fda3ae24e04a4e8c9722dafa32b97e364f6e8bf5814f1504943c4b3"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"
  depends_on "pcre2"

  uses_from_macos "python"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    rewrite_shebang detected_python_shebang(use_python_from_path: true), "bin/cppcms_tmpl_cc"

    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_CXX_STANDARD=11",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DPYTHON=#{which("python3")}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"hello.cpp").write <<~CPP
      #include <cppcms/application.h>
      #include <cppcms/applications_pool.h>
      #include <cppcms/service.h>
      #include <cppcms/http_response.h>
      #include <iostream>
      #include <string>

      class hello : public cppcms::application {
          public:
              hello(cppcms::service& srv): cppcms::application(srv) {}
              virtual void main(std::string url);
      };

      void hello::main(std::string /*url*/)
      {
          response().out() <<
              "<html>\\n"
              "<body>\\n"
              "  <h1>Hello World</h1>\\n"
              "</body>\\n"
              "</html>\\n";
      }

      int main(int argc,char ** argv)
      {
          try {
              cppcms::service srv(argc,argv);
              srv.applications_pool().mount(
                cppcms::applications_factory<hello>()
              );
              srv.run();
              return 0;
          }
          catch(std::exception const &e) {
              std::cerr << e.what() << std::endl;
              return -1;
          }
      }
    CPP

    port = free_port
    (testpath/"config.json").write <<~JSON
      {
          "service" : {
              "api" : "http",
              "port" : #{port},
              "worker_threads": 1
          },
          "daemon" : {
              "enable" : false
          },
          "http" : {
              "script_names" : [ "/hello" ]
          }
      }
    JSON
    system ENV.cxx, "hello.cpp", "-std=c++11", "-L#{lib}", "-lcppcms", "-o", "hello"
    with_test_process("./hello", "-c", "config.json") do
      sleep 5 # grace time for server start
      assert_match "Hello World", shell_output("curl http://127.0.0.1:#{port}/hello")
    end
  end
end
