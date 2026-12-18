import { feedPlugin } from "@11ty/eleventy-plugin-rss";

export const config = {
  dir: {
    input: ""
  }
};

export default function(eleventyConfig) {
    eleventyConfig.addPassthroughCopy("games.css");
    eleventyConfig.addPassthroughCopy("mobile.css");
    eleventyConfig.addPassthroughCopy("main.css");
    eleventyConfig.addPassthroughCopy("images/**/*");
    eleventyConfig.addPassthroughCopy("files/**/*");
    eleventyConfig.addPassthroughCopy("fonts/**/*");
    	eleventyConfig.addPlugin(feedPlugin, {
		type: "atom", // or "rss", "json"
		outputPath: "/feed.xml",
		collection: {
			name: "post", // iterate over `collections.post`
			limit: 0,     // 0 means no limit
			sort: "auto",  // or "descending", "ascending"
		},
		metadata: {
			language: "en",
			title: "George's Blog",
			subtitle: "A blog, but written by George",
			base: "https://eltzroth.me/",
			author: {
				name: "George Eltzroth",
				email: "", // Optional
			}
		}
	});
};