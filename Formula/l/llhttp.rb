class Llhttp < Formula
  desc "Port of http_parser to llparse"
  homepage "https://llhttp.org/"
  url "https://github.com/nodejs/llhttp/archive/refs/tags/release/v9.5.0.tar.gz"
  sha256 "956d68fbe263eecd774aadc4e8880fdb380526f712745ab4ee1402d251a3b362"
  license "MIT"
  compatibility_version 3

  bottle do
    manifest_sha256 "7b53577c8d15dd9ebf661eb8fc229a7dc73a23909146570bb5d29ba971d3346c"
    sha256 cellar: :any, arm64_golden_gate: "77e551b9c6d2506b8561ccebc9696d4fe9cb08250e7803a51b691c756dd2dc0d"
    sha256 cellar: :any, arm64_tahoe:       "277e4e455358ad8c08826041e5a79b708463aedee6b8940beb618bd5180d4e21"
    sha256 cellar: :any, arm64_sequoia:     "e70a5938fecbc0d0f7a99cfae9b1f568790290a36373bb1dd003ba9cd92a26bd"
    sha256 cellar: :any, arm64_linux:       "84e95a1f3363e83d05c0b28aebd33761de77b8de986f05447845bf87556ed368"
    sha256 cellar: :any, x86_64_linux:      "c44241a755eb2d561d375b5d4f7ecfda7007ccd500688b7967eced1811d2ee71"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~'C'
      #include <stdio.h>
      #include <string.h>
      #include <llhttp.h>

      int handle_on_message_complete(llhttp_t* parser) {
        fprintf(stdout, "Message completed!\n");
        return 0;
      }

      int main(void) {
        llhttp_t parser;
        llhttp_settings_t settings;
        llhttp_settings_init(&settings);
        settings.on_message_complete = handle_on_message_complete;
        llhttp_init(&parser, HTTP_BOTH, &settings);

        const char* request = "GET / HTTP/1.1\r\n\r\n";
        int request_len = strlen(request);
        enum llhttp_errno err = llhttp_execute(&parser, request, request_len);

        if (err == HPE_OK) {
          fprintf(stdout, "Successfully parsed!\n");
          return 0;
        } else {
          fprintf(stderr, "Parse error: %s %s\n", llhttp_errno_name(err), llhttp_get_error_reason(&parser));
          return 1;
        }
      }
    C
    system ENV.cc, "test.c", "-o", "test", "-L#{lib}", "-lllhttp"
    assert_equal "Message completed!\nSuccessfully parsed!\n", shell_output("./test")
  end
end
