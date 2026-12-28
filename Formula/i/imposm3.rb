class Imposm3 < Formula
  desc "Imports OpenStreetMap data into PostgreSQL/PostGIS databases"
  homepage "https://imposm.org/docs/imposm3/latest/"
  url "https://github.com/omniscale/imposm3/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "085af7c015f638c1dd06caad354030406b57f0e48a5d9873d4cd359c2ec0ce3e"
  license "Apache-2.0"
  head "https://github.com/omniscale/imposm3.git", branch: "master"

  bottle do
    manifest_sha256 "f8fe69f553cbb3036526e25951b9a64453c2f97e33d8bd71b6797078456c8373"
    sha256 cellar: :any, arm64_golden_gate: "4e65934c3e5cb2435dccfa6fc5d0c4db6e59c7eb785f921d6aa4438d2cab59d3"
    sha256 cellar: :any, arm64_tahoe:       "b09c752efb998a0cc82707b85314a4e2f59d498ba31d36a74a5caf245e4ba300"
    sha256 cellar: :any, arm64_sequoia:     "e857f43245c55dbe9179bd66468000734eac4dcbb58ac89bbc50250729554377"
    sha256 cellar: :any, arm64_linux:       "d938256deeb898491cefbfd6fc858ad5b5f4ffcd49b59c2a132c96b7e4165861"
    sha256 cellar: :any, x86_64_linux:      "c5478519c41fc40b173b6555e6d6d3fd5c0ca031c9868f342a57956d4e409552"
  end

  depends_on "go" => :build
  depends_on "osmium-tool" => :test
  depends_on "geos"
  depends_on "leveldb"

  deny_network_access!

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    ENV["CGO_LDFLAGS"] = "-L#{formula_opt_lib("geos")} -L#{formula_opt_lib("leveldb")}"
    ENV["CGO_CFLAGS"] = "-I#{formula_opt_include("geos")} -I#{formula_opt_include("leveldb")}"

    ldflags = "-X github.com/omniscale/imposm3.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"imposm"), "cmd/imposm/main.go"
  end

  test do
    (testpath/"sample.osm.xml").write <<~XML
      <?xml version='1.0' encoding='UTF-8'?>
      <osm version="0.6">
        <bounds minlat="51.498" minlon="7.579" maxlat="51.499" maxlon="7.58"/>
      </osm>
    XML

    (testpath/"mapping.yml").write <<~YAML
      tables:
        admin:
          columns:
          - name: osm_id
            type: id
          - name: geometry
            type: geometry
          - key: name
            name: name
            type: string
          - name: type
            type: mapping_value
          - key: admin_level
            name: admin_level
            type: integer
          mapping:
            boundary:
            - administrative
          type: polygon
    YAML

    assert_match version.to_s, shell_output("#{bin}/imposm version").chomp

    system "osmium", "cat", testpath/"sample.osm.xml", "-o", "sample.osm.pbf"
    system bin/"imposm", "import", "-read", testpath/"sample.osm.pbf", "-mapping", testpath/"mapping.yml",
            "-cachedir", testpath/"cache"

    assert_path_exists testpath/"cache/coords/LOG"
    assert_path_exists testpath/"cache/nodes/LOG"
    assert_path_exists testpath/"cache/relations/LOG"
    assert_path_exists testpath/"cache/ways/LOG"
  end
end
