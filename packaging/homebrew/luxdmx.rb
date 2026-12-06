class Luxdmx < Formula
  desc "Control DMX lighting over Art-Net 4 and sACN via CLI or MCP"
  homepage "https://github.com/raydeoliveira/luxdmx"
  url "https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.0/luxdmx-0.2.0-macos-arm64.tar.gz"
  sha256 "afbab683af67be306ccfdd589963b6164a553e6ee632ce412539ba545e06ca5d"
  license :cannot_represent

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    bin.install "luxdmx"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "luxdmx 0.2.0", shell_output("#{bin}/luxdmx --version")
    describe_json = shell_output("#{bin}/luxdmx --describe")
    assert_match "\"schema_version\":1", describe_json
    solve_json = shell_output("#{bin}/luxdmx solve --gel L201 --dim 80 --fixture aputure-600c-rgbww --json")
    assert_match "\"L201\"", solve_json
  end
end
