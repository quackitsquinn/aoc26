module day3;

import std::io;
import std::core::mem;
import std::core::string;
import std::math::vector;

alias Vec2 = sz[<2>];

fn bool Vec2.is_less_than(Vec2* self, Vec2 other)
{
	return self.x < other.x && self.y < other.y;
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
	) && self.is_tree_at({ base.x, base.y + size }) && 
	self.is_tree_at({ base.x + size, base.y + size });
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
		while (try is_box = forest.forms_box(pos, size)) {
			defer size += 1;
			if (is_box) {
				io::printfn("found box at %s with size %s", pos, size);
				n_boxes += 1;
			}
		}
	
	}

	io::printn(n_boxes);
}