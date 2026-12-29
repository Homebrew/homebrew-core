class Rasqal < Formula
  desc "RDF query library"
  homepage "https://librdf.org/rasqal/"
  url "https://download.librdf.org/source/rasqal-0.9.33.tar.gz"
  sha256 "6924c9ac6570bd241a9669f83b467c728a322470bf34f4b2da4f69492ccfd97c"
  license any_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later", "Apache-2.0"]
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?rasqal[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "2dfadea71eca8a6663603a11b94163fffde6b2085cf839989b1eacf01ee0c454"
    sha256 cellar: :any, arm64_golden_gate: "fcd4b6ebd5c1dd808f9995b71f23946fc6e360d59e3685b13e93c0dd58d23d3f"
    sha256 cellar: :any, arm64_tahoe:       "8ea7e7c946c2d0eb3348a185a61fdf7026644da49038549605dcaecf58e2937f"
    sha256 cellar: :any, arm64_sequoia:     "0e93642563ff32fcafb82380bf9508a78b55dffa6afd9dcf9a9be52bc2ef7a0b"
    sha256 cellar: :any, arm64_linux:       "0b4aeb8a59a7786fd508f25c3d88abbdf442b697d60bf56e84a058afed43832e"
    sha256 cellar: :any, x86_64_linux:      "180a6a9ad0fced7d574d374d1840bc7b05236603d112a45433612ba000b8f141"
  end

  depends_on "pkgconf" => [:build, :test]
  depends_on "raptor"

  on_linux do
    depends_on "libuuid"
  end

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-pre-0.4.2.418-big_sur.diff"
    type :unofficial
  end

  allow_network_access! :test

  def install
    system "./configure", "--with-html-dir=#{share}/doc", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"data.nt").write <<~EOS
      <http://example.org/bob> <http://xmlns.com/foaf/0.1/name> "Bob" .
      <http://example.org/alice> <http://xmlns.com/foaf/0.1/name> "Alice" .
    EOS

    query = "SELECT ?name WHERE { ?p <http://xmlns.com/foaf/0.1/name> ?name } ORDER BY ?name"
    output = shell_output("#{bin}/roqet -q -i sparql -r csv -F ntriples -D #{testpath}/data.nt -e '#{query}' 2>&1", 2)
    assert_equal "name\r\nAlice\r\nBob\r\n", output

    (testpath/"test.c").write <<~C
      #include <rasqal.h>

      int main(void) {
        rasqal_world *world = rasqal_new_world();
        if (!world || rasqal_world_open(world)) return 1;

        rasqal_query *query = rasqal_new_query(world, "sparql", NULL);
        if (!query) return 1;
        if (rasqal_query_prepare(query, (const unsigned char *)"SELECT ?s WHERE { ?s ?p ?o }", NULL)) return 1;

        rasqal_free_query(query);
        rasqal_free_world(world);
        return 0;
      }
    C

    pkgconf_flags = shell_output("pkgconf --cflags --libs rasqal").chomp.split
    system ENV.cc, "test.c", "-o", "test", *pkgconf_flags
    system "./test"
  end
end
