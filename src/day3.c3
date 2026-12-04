module day3;

import std::io;
import std::core::mem;
import std::core::string;
import std::math::vector;
import std::math;
import std::os;
import std::collections::list;

alias Vec2 = sz[<2>];

fn bool Vec2.is_less_than(Vec2* self, Vec2 other)
{
	return self.x < other.x && self.y < other.y;
}

fn Vec2 Vec2.taxicab(Vec2* self, Vec2 other)
{
	//return { math::abs(self.x - other.x), math::abs(self.y - other.y) };

	return { (other.x - self.x), (other.y - self.y) };
}

fn sz Vec2.sum(Vec2* self)
{
	return self.x + self.y;
}

struct Forest
{
	// row major, y,x
	bool[][] forest;
	Vec2 size;
}

fn bool[] read_line(String line)
{
	bool[] buf = mem::alloc_array(bool, line.len);
	foreach (idx, chr : line)
	{
		buf[idx] = (chr == '#');
	}


	return buf;
}

fn bool Forest.is_tree_at(Forest* self, Vec2 at)
{
	return self.forest[at.y][at.x];
}

fn Forest create_forest(String src)
{
	sz n_rows = src.count("\n");
	sz n_cols = src.index_of_char('\n')!!;

	io::printfn("loading table with %s rows and %s columns", n_rows, n_cols);

	bool[][] forest = mem::alloc_array(bool[], n_cols);

	Splitter tokenizer = src.tokenize("\n");
	sz i               = 0;
	while (try line = tokenizer.next())
	{
		defer i++;
		forest[i] = read_line(line);
	}

	return { forest, { n_cols, n_rows } };
}

fn void Forest.free(self)
{
	foreach (line : self.forest)
	{
		free(line);
	}
	free(self.forest);
}

excuse TREE_NOT_FOUND, OUT_OF_BOUNDS;

fn Vec2? Forest.walk(Forest* self, Vec2 start, Vec2 dir)
{
	Vec2 cpos = start;
	while (cpos.is_less_than(self.size))
	{
		if (self.is_tree_at(cpos))
		{
			return cpos;
		}
		cpos += dir;
	}

	return TREE_NOT_FOUND~;
}

fn bool Forest.is_oob(Forest* self, Vec2 vec)
{
	if (vec.x >= self.size.x || vec.y >= self.size.y || vec.x < 0 || vec.y < 0)
	{
		return true;
	}
	return false;
}

fn bool? Forest.forms_box(Forest* self, Vec2 base, sz size)
{
	if (base.x + size >= self.size.x || base.y + size >= self.size.y)
	{
		return OUT_OF_BOUNDS~;
	}

	return self.is_tree_at(
		base
	) && self.is_tree_at(
		{ base.x + size, base.y }
	) && self.is_tree_at({ base.x, base.y + size }) && self.is_tree_at({ base.x + size, base.y + size });
}

fn bool Forest.forms_angled_box(Forest* self, Vec2 p1, Vec2 p2)
{
	Vec2 dist = p2.taxicab(p1);

	sz x    = p2.x - dist.y;
	sz y    = p2.y + dist.x;
	Vec2 p3 = { x, y };

	if (self.is_oob(p3))
	{
		io::printfn("p3 %s out of bounds", p3);
		return false;
	}

	if (!self.is_tree_at(p3))
	{
		io::printfn("p3 %s is not a tree", p3);
		return false;
	}

	x = p1.x - dist.y;
	y = p1.y + dist.x;
	Vec2 p4 = { x, y };

	if (self.is_oob(p4))
	{
		io::printfn("p4 %s out of bounds", p4);
		return false;
	}

	if (!self.is_tree_at(p4))
	{
		io::printfn("p4 %s is not a tree", p4);
		return false;
	}

	return true;
}


fn void? day3()
{
	io::printn("aoc day 3!");
	String input_raw = (String)io::file::load(mem, "resources/day3.txt")!;
	defer free(input_raw);
	Forest forest = create_forest(input_raw);
	defer forest.free();

	io::printfn("loaded forest with size %s", forest.size);

	sz i       = 0;
	sz n_boxes = 0;

	while OUTER: (i < forest.size.x * forest.size.y)
	{
		defer i += 1;
		Vec2 pos = { i % forest.size.y, i / forest.size.x };
		if (!forest.is_tree_at(pos))
		{
			continue;
		}

		sz size = 1;
		while (try is_box = forest.forms_box(pos, size))
		{
			defer size += 1;
			if (is_box)
			{
				io::printfn("found box at %s with size %s", pos, size);
				n_boxes += 1;
			}
		}
	}

	io::printfn("found %s aligned boxes", n_boxes);

	// OKAY. so. I literally spent like two hours trying to do this the smart way. I failed.
	// Then I had the thought: im doing this in C3! I can just. force my computer to do 1 million comparisons.

	// First step of the brute force approach: collect all the trees as vectors:

	i = 0;

	List{Vec2} trees;
	trees.init(mem);
	defer trees.free();

	while (i < forest.size.x * forest.size.y)
	{
		defer i += 1;
		Vec2 pos = { i % forest.size.y, i / forest.size.x };

		if (forest.is_tree_at(pos))
		{
			trees.push(pos);
		}
	}

	io::printn(trees);
	sz n_trees         = trees.len();
	sz unaligned_boxes = 0;
	i = 0;
	while (try tree = trees.pop())
	{
		defer i += 1;
		io::printfn("tree %s out of %s", i, n_trees);
		foreach (other_tree : trees)
		{
			Vec2 p1 = tree;
			Vec2 p2 = other_tree;

			Vec2 dist = p2.taxicab(p1);

			sz x    = p2.x - dist.y;
			sz y    = p2.y + dist.x;
			Vec2 p3 = { x, y };

			if (forest.is_oob(p3))
			{
				io::printfn("p3 %s out of bounds", p3);
				continue;
			}

			if (!trees.contains(p3))
			{
				io::printfn("p3 %s is not a tree", p3);
				continue;
			}

			x = p1.x - dist.y;
			y = p1.y + dist.x;
			Vec2 p4 = { x, y };

			if (!trees.contains(p4))
			{
				io::printfn("p4 %s out of bounds", p4);
				continue;
			}

			if (!forest.is_tree_at(p4))
			{
				io::printfn("p4 %s is not a tree", p4);
				continue;
			}

			unaligned_boxes += 1;
		}
	}

	io::printfn("found %s unaligned trees!", unaligned_boxes);
	io::printfn("found %s total boxes", unaligned_boxes + n_boxes);
}