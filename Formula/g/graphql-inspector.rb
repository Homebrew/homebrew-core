class GraphqlInspector < Formula
  desc "Validate schema, get schema change notifications, validate operations, and more"
  homepage "https://the-guild.dev/graphql/inspector"
  url "https://registry.npmjs.org/@graphql-inspector/cli/-/cli-8.0.1.tgz"
  sha256 "099e30149e2e779d3fc68218d4104045b338592a6b78174c2cce41e2eeaf724d"
  license "MIT"

  bottle do
    manifest_sha256 "555e898fb36f8d3230637d264fe8c1da6112af83852d952b7174ea486fced8be"
    sha256 cellar: :any_skip_relocation, all: "a8f75d6a63e8f33484778c99e509d2177974da6d92749b696d49588af6e1a219"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    (testpath/"oldSchema.graphql").write <<~GRAPHQL
      type Query {
        hello: String
      }
    GRAPHQL

    (testpath/"newSchema.graphql").write <<~GRAPHQL
      type Query {
        hello: String
        world: String
      }
    GRAPHQL

    diff_output = shell_output("#{bin}/graphql-inspector diff oldSchema.graphql newSchema.graphql")
    assert_match "Object field Query.world was added", diff_output
    assert_match "No breaking changes detected", diff_output

    system bin/"graphql-inspector", "introspect", "oldSchema.graphql"
    assert_path_exists "graphql.schema.json"
  end
end
