class Resvg < Formula
  desc "SVG rendering tool and library"
  homepage "https://github.com/linebender/resvg"
  url "https://github.com/linebender/resvg/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "ea1217acbbc07a5260ebf824503cb75d4080493485235cbe67f97e7921b076ba"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/linebender/resvg.git", branch: "main"

  bottle do
    manifest_sha256 "4aca9e81ccecb5652b3b1539c4d7984aaed09b674880dbe9d2b1c6e3026822ca"
    sha256 cellar: :any, arm64_golden_gate: "7de8b5c5b7b73d6f2a330b7d7483a39fe7f36d72358fc9972afc8497e6fa9d6a"
    sha256 cellar: :any, arm64_tahoe:       "af74a8750f8cc43e8c625f36f104b375743c5a1f5022fc9739da4bcd163a8304"
    sha256 cellar: :any, arm64_sequoia:     "dbb2d64f38a44c48818c67e1980184c39844b37f81f465986a671d30f1c11c06"
    sha256 cellar: :any, arm64_linux:       "05615460fae26ab89895c245c4479d99d636b0da32be8bfd2748fcff8afbfd44"
    sha256 cellar: :any, x86_64_linux:      "b53034316b4215cdd9029711dee5ae873827a15f34642ca32b56820a39b8ae29"
  end

  depends_on "cargo-c" => :build
  depends_on "rust" => :build
  depends_on "pkgconf" => :test

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/usvg")
    system "cargo", "install", *std_cargo_args(path: "crates/resvg")

    system "cargo", "cinstall", "--jobs", ENV.make_jobs.to_s, "--release", "--locked",
                    "--manifest-path", "crates/c-api/Cargo.toml",
                    "--prefix", prefix, "--libdir", lib
  end

  test do
    (testpath/"circle.svg").write <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" height="100" width="100" version="1.1">
        <circle cx="50" cy="50" r="40" />
      </svg>
    SVG

    system bin/"resvg", testpath/"circle.svg", testpath/"test.png"
    assert_path_exists testpath/"test.png"

    system bin/"usvg", testpath/"circle.svg", testpath/"test.svg"
    assert_path_exists testpath/"test.svg"

    (testpath/"test.c").write <<~C
      #include <stdlib.h>
      #include <stdio.h>
      #include <resvg.h>

      int main(int argc, char **argv) {
        resvg_init_log();
        resvg_options *opt = resvg_options_create();
        resvg_options_load_system_fonts(opt);

        resvg_render_tree *tree;
        int err = resvg_parse_tree_from_file(argv[1], opt, &tree);
        resvg_options_destroy(opt);
        if (err != RESVG_OK) {
            printf("Error id: %i\\n", err);
            abort();
        }

        resvg_size size = resvg_get_image_size(tree);
        int width = (int)size.width;
        int height = (int)size.height;

        printf("%d %d\\n", width, height);
        resvg_tree_destroy(tree);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs resvg").chomp.split
    system ENV.cc, "test.c", "-o", "test", *flags
    assert_equal "160 35", shell_output("./test #{test_fixtures("test.svg")}").chomp
  end
end
