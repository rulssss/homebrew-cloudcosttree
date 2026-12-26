class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.50/cloudcosttree-darwin-arm64"
      sha256 "e86f335321677c986ae314601835507a48e5c5f6e75fbb8825bc506d0e9ac8fb"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.50/cloudcosttree-darwin-amd64"
      sha256 "c774a6eea7653c23ff843f17033e76faa0e40a2425e5bc12480300b5c509cf33"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.50/cloudcosttree-linux-arm64"
      sha256 "77d1d417f8e1f5573c87ec14f2de7395733c8adb3ce7f9af43dd154299c7e7d2"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.50/cloudcosttree-linux-amd64"
      sha256 "433edfa52f0dd02ba9e85fac334eea18776b3eb228709d771807f736d5e7699f"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.50/prices.json"
    sha256 "11a5b8fcb2986ea564ff05b339e37272c25eef8530a9d8009db1e8fbcbebcbc9"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
