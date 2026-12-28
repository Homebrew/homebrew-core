class Canfigger < Formula
  desc "Simple configuration file parser library"
  homepage "https://andy5995.github.io/canfigger/"
  url "https://github.com/andy5995/canfigger/releases/download/v0.3.3/canfigger-0.3.3.tar.xz"
  sha256 "0e129328a76a793842a0c3bd213fb6bf21d2e319bb34ffd947f859f77abd6d06"
  license "MIT"
  compatibility_version 1
  head "https://github.com/andy5995/canfigger.git", branch: "trunk"

  bottle do
    manifest_sha256 "9a436281d230a60d5bcfb123f5fb0c2f93e56c24afe74bb97a893ec350fbc620"
    sha256 cellar: :any, arm64_golden_gate: "8a2e2ab052ade969fef4896d212787aff437ff7f885260235074ad83cfa22832"
    sha256 cellar: :any, arm64_tahoe:       "d83067c2d484e52c3b325df5f4e45a0dac5388c823a4ad9b1c2c1d8bba2c205d"
    sha256 cellar: :any, arm64_sequoia:     "bb49d600bae4839d48393529e9fd534a120b562c66de9634a3410c9de623e771"
    sha256 cellar: :any, arm64_linux:       "28fde4125441d802ec3622421fcb3a421498f84c9730a8b7e2da558cce2ca732"
    sha256 cellar: :any, x86_64_linux:      "883d3778a92d179901016375bc3ac7052fd01617b934a0b23572abf66bded199"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build

  deny_network_access!

  def install
    system "meson", "setup", "build", "-Dbuild_tests=false", "-Dbuild_examples=false", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.conf").write <<~EOS
      Numbers = list, one , two, three, four, five, six, seven
    EOS

    (testpath/"test.c").write <<~C
      #include <canfigger/canfigger.h>
      #include <stdio.h>

      int main()
      {
        char *file = "test.conf";
        struct Canfigger *config = canfigger_parse_file(file, ',');

        if (!config)
          return -1;

        while (config != NULL)
        {
          printf("Key: %s, Value: %s\\n", config->key,
                  config->value != NULL ? config->value : "NULL");

          char *attr = NULL;
          canfigger_free_current_attr_str_advance(config->attributes, &attr);
          while (attr)
          {
            printf("Attribute: %s\\n", attr);

            canfigger_free_current_attr_str_advance(config->attributes, &attr);
          }

          canfigger_free_current_key_node_advance(&config);
          putchar('\\n');
        }

        return 0;
      }
    C

    system ENV.cc, "test.c", "-L#{lib}", "-lcanfigger", "-o", "test"
    assert_match <<~EOS, shell_output("./test")
      Key: Numbers, Value: list
      Attribute: one
      Attribute: two
      Attribute: three
      Attribute: four
      Attribute: five
      Attribute: six
      Attribute: seven
    EOS
  end
end
