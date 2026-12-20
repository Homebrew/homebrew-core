class Redland < Formula
  desc "RDF Library"
  homepage "https://librdf.org/"
  url "https://download.librdf.org/source/redland-1.0.17.tar.gz"
  sha256 "de1847f7b59021c16bdc72abb4d8e2d9187cd6124d69156f3326dd34ee043681"
  license any_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later", "Apache-2.0"]
  revision 1
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?redland[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "c6d96de28041e8fe996f12fb4ec3eef1e93a38642802a07e54de6d2f3e039c85"
    sha256 arm64_golden_gate: "ce3c2da5a9ae6f82407f2c16e5982ffa47b0db7dc2355e19856743688c50550b"
    sha256 arm64_tahoe:       "1b56c9103ed57b50456b6d6c5d3d200914061b0f405e603c76bf25996bd0a47f"
    sha256 arm64_sequoia:     "af984fe916007ad77034e5b0d0e47074c221b195eb042d2bfe3e18dab471e9b8"
    sha256 arm64_linux:       "02d0787f49331e3a9a603a711ccfe9cca116bb2ce854329aef01459f6f82201f"
    sha256 x86_64_linux:      "37456051250a8d3f57fd669fcf0158023063e6ff7c854060b3723df5f8b78b9d"
  end

  depends_on "pkgconf" => :build
  depends_on "libtool"
  depends_on "raptor"
  depends_on "rasqal"
  depends_on "sqlite"
  depends_on "unixodbc"

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-pre-0.4.2.418-big_sur.diff"
    type :unofficial
  end

  deny_network_access!

  def install
    system "./configure", "--with-bdb=no",
                          "--with-mysql=no",
                          "--with-sqlite=yes",
                          *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <redland.h>

      int main(int argc, char *argv[]) {
        librdf_world* world;
        librdf_storage* storage;
        librdf_model* model;
        librdf_statement *statement;

        world = librdf_new_world();
        librdf_world_open(world);
        storage = librdf_new_storage(world, "file", "file.rdf", NULL);
        model = librdf_new_model(world, storage, NULL);
        statement = librdf_new_statement_from_nodes(
          world,
          librdf_new_node_from_uri_string(world, (const unsigned char*) "https://example.org/"),
          librdf_new_node_from_uri_string(world, (const unsigned char*) "http://purl.org/dc/elements/1.1/title"),
          librdf_new_node_from_literal(world, (const unsigned char*) "Homebrew was here", NULL, 0)
        );

        librdf_model_add_statement(model, statement);
        librdf_free_statement(statement);
        librdf_free_model(model);
        librdf_free_storage(storage);
        librdf_free_world(world);

        return 0;
      }
    C

    (testpath/"file.rdf").write <<~XML
      <?xml version="1.0"?>
      <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#"
          xmlns:dc="http://purl.org/dc/elements/1.1/">
        <rdf:Description rdf:about="https://example.org">
          <dc:title>Example Site</dc:title>
          <dc:creator>Internet Assigned Numbers Authority</dc:creator>
          <dc:description>
            This domain is for use in illustrative examples in documents.
            You may use this domain in literature without prior coordination or asking for permission.
          </dc:description>
        </rdf:Description>
      </rdf:RDF>
    XML

    includes = %W[
      -I#{include}
      -I#{formula_opt_include("raptor")}/raptor2
      -I#{formula_opt_include("rasqal")}/rasqal
    ]

    libs = %W[
      -L#{lib}
      -L#{formula_opt_lib("raptor")}
      -L#{formula_opt_lib("rasqal")}
      -lrdf -lraptor2 -lrasqal
    ]

    system ENV.cc, *includes, "test.c", *libs, "-o", "test"
    system testpath/"test"

    expected = <<~EOS
      #{" " * 2}<rdf:Description rdf:about="https://example.org/">
      #{" " * 4}<ns0:title xmlns:ns0="http://purl.org/dc/elements/1.1/">Homebrew was here</ns0:title>
      #{" " * 2}</rdf:Description>
    EOS
    assert_match expected, (testpath/"file.rdf").read
  end
end
