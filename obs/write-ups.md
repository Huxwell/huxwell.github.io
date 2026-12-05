# Engineering Stories

Dec 5, 2026 

## End-to-end vs. staged pipelines: the sugar beet story

### The general idea

When you have huge volumes of data that is more or less correctly labeled, an end-to-end model without handcrafted pieces gives the best results. You can hear Yann LeCun or Andrew Ng making this point. For example, systems that detect human emotion work better if you feed the raw picture of a person into the system, rather than first identifying the face or the head and then classifying the result of the detection.

I saw this well when working on a system that recognized distracted driving: feeding the whole picture to the network and letting it make the final decision, a closed-loop, end-to-end system, gave the best results overall.

However, there is a problem. If you struggle to get a really good dataset, where good means huge and mostly correctly labeled, or if the system doesn't perform as well as you want, then the more end-to-end your solution is, the harder it is to debug and understand which piece is not working well.

To me it seems we're on a continuum. Initially we want heavily supervised systems that work like an open-loop simulation: we solve various subtasks, and at the end we have something, a neural network or handcrafted rules, that makes the final prediction or decision. Later on, once the dataset grows, the project gets enough resources and scale and early adoption, and the proof of concept has been accepted by all stakeholders, you modify your solution to be more end-to-end. You can still keep the heads for debugging, but you want the whole system to do all it needs to by itself, rather than focus on small partial decisions.

*Note: I'm using "open loop" and "closed loop" loosely here, as an analogy. In control theory they are about feedback at run time. I mean how much you hand-hold the model: heavy supervision of intermediate steps versus very little guidance beyond the final outcome.*

I have two stories that showcase this really well.

### Story 1: sugar beets

A client asked us to build a system that looks at beets, the vegetables you use to produce sugar. In Germany, Italy, Poland and Ukraine you have huge fields, and you gather thousands of tons of beets. The beets are cut into small slices, which look a bit like curly snacks. The slices are turned into juice, which is crystallized and cleaned, and then you get your sugar.

The problem is what comes in before the machine that cuts the beets. Small stones may damage the knives. Huge stones, pieces of wood, branches and leaves mixed into the product mean lower quality, and the supplier is paid by the weight of the product. You want to detect and grade this, ideally automatically, either to adjust the price or to decide whether the product needs more cleanup before it goes into the machine. There are also two more problems: mold and rot.

We were asked to design a system that outputs the percentage of actual beets, leaves, branches, stones, mold and rotten beets, ideally as a percentage of mass, based only on pictures. This was the early convolutional network, supervised training era.

I was a newcomer in the company. My lead at the time, who was brilliant by the way, had an idea. I was leaning towards instance segmentation or object detection. He was leaning towards end-to-end regression: a system that outputs the percentage of each substance in the photographed mass. I admire his boldness in proposing a very simple solution. It requires little engineering, it's elegant and easy to deploy, because regression models tend to be pretty simple, don't need much post-processing, and are usually really fast.

We trained some models on some data and got the mean average percentage error below 5%, which was really great news.

### Why I didn't trust it

However, this didn't sit right with me. I had a strong feeling that I didn't trust this model, but I wasn't able to explain why.

My thinking was this. Say you hire security to work in a mall, and suddenly they stop going to work, but you're in a low-theft area and everybody is used to having security around, so there are no robbery attempts. One day the security guy starts going to work only a few times a week, maybe once a week, then stops coming altogether. He's still collecting his paycheck, and he has 100% accuracy, you may say, because there are no robberies.

To me, our problem seemed more like anomaly detection: the good data has a huge representation in our training set.

So I designed what you could call a model, but it was a function that returned hard-coded values: beets 94%, stones 0.05%, leaves 1%, and so on, adding up to 100%. My model had a mean average percentage error of 8%, compared to 5% for our model. So I had an almost-as-good model, and mine was one line of code returning six values. I think it was a pretty funny demonstration of why we could not continue with an approach that initially seemed so compelling.

### What we tried next

We started to investigate more and more. Initially we thought we could use class weights in our data loader, so that the underrepresented cases would have more influence on the regression model. But we couldn't train the regression model much better, and our scores weren't improving. We started looking at the F-score of each class, and that gave us bad scores all along the way.

Then we realized we had one more problem: our labeling was not reliable at all. To learn that, we had to give the same data to the people responsible for labeling on the client's side. It was a bit tricky, but I felt we had no other option. We realized it's really hard to label this just by looking at the images. We were able to prove that even our client was not able to label this data reliably: when they labeled the same picture on different days, they would sometimes give half a percent and sometimes six percent to, say, leaves and branches. With data that noisy, regression would not be feasible at all.

I don't regret testing the easiest solution. That's how you should do things. We tested it and it didn't work that well.

### What we ended up doing

We built an instance segmentation pipeline, because instance segmentation was something everybody could label correctly: you follow the outlines of the objects. Even though the client cared about the percentage of mass rather than coloring a picture, we were able to estimate the volume of each object. We had reference densities, so we took the instances, estimated their volumes, and assumed that the final mass of an object is volume times density. We got the final percentages analytically. This worked really well, the client was happy, we deployed it, and that's the end of the story.

### Lesson

It's good to move back a step or two in the AI and machine learning model hierarchy. Pick something that requires more detailed knowledge and deeper supervision whenever you're not able to reliably get well-labeled data.

The second story is similar, but slightly more complex, so I'm leaving it for another time.


## Leading a project with no manager: escalation, managing up, and a clean handoff
### The situation
I was a senior engineer on a project, and the lead engineer had left our company. Then my manager left too, and I was the most experienced person on the team. I also had the longest tenure in the company and in this particular project. I felt that I needed to deliver the project and make it work.
We didn't get a replacement for the two colleagues who left. The business analyst and a scrum master who had helped us initially were also reassigned to different projects. Suddenly I was left with four more engineers who relied on me, a client, and no guidance from our company. A manager was assigned to us, but he was leading three different projects, and we got one meeting a month with him. He was not very engaged, because the other projects were pressing him. He accepted our timesheets and approved vacation requests and sick leaves for my teammates, but that was it.
So I was handling Jira, Scrum, client requirements, assigning roles, deciding what we do, and navigating many different stakeholders on the client side. These were subject matter experts who were technical, but not in the sense of being computer scientists or developers. Some were responsible for networking, for putting the edge devices on which we deployed our models in the field, and for providing storage for data from cameras and proximity sensors. It was a huge mess, a huge responsibility and a very unclear set of expectations. I was grinding really hard to deliver this project: working on weekends and in the evenings, and meeting with the client.
The conflicts
Initially my conflict was twofold. One stakeholder on the client side was quite frustrated that things weren't working as fast as he would like. Maybe he was frustrated with me because I was young and inexperienced. He was almost retired, a very serious man, and I was a fresh university graduate.
The other conflict was me trying to get my manager to manage us. At first, in a shy manner, I sent him some messages and put meetings in his calendar. He would come late to those meetings and leave me waiting for 15 or 20 minutes. So my messaging to him became more and more insistent. Maybe he didn't experience it as a conflict, but from my perspective I had a serious problem with him not providing us with guidance.
### Escalation
After all this grinding and crunching, we were able to deliver the solution, and the client was happy. I was very proud of it. Afterwards I was promoted to lead. On the next project I was leading two, because I was de facto leading this one as well.
In hindsight, I think it was good that I escalated in a linear manner. Since direct communication with my manager didn't work, I went up to his manager, who was also unavailable, then one level up, and eventually I was able to get a one-on-one with one of our directors. I think this was a huge step in my career, because it explained my situation to me.
The director told me two things.
First, the engagement was priced for a much smaller team than the work needed, so management support was thin. There had been multiple attempts to renegotiate the terms, and we had very high inflation at the time. The client wasn't willing to increase headcount or rates, so only a fraction of a manager's time was included, and that's what the engagement covered. This also meant I was sort of set up for failure: I wasn't getting any cavalry. It was a time-and-material project, where the client gets particular goals and milestones done. So I should make sure my back was covered: document what I'm doing, work at a steady pace, and not do any unpaid overtime, because it would be unpaid whether or not the project succeeded. That's not on us; we're doing our job.
Frankly, I ignored this part of the advice. I kept crunching and grinding, and I delivered the project in great shape. But it cost me a lot of spare weekends, afternoons and evenings. I learned a lot, but nobody paid me for that, and nobody really appreciated this work.
Second, I had communicated pretty clearly to this director that this was the first project I was de facto leading, that I didn't want it to fail, and that it was a personal ambition of mine. So the director figured they would give me some mentorship and advice, and this advice was really great. It was about managing up, or managing your manager. The director told me: your manager is extremely busy, and they don't know the details of the situation. They don't have enough resources to dive deep into your project and provide you guidance. Instead, you need to give tasks to your manager, and if those tasks are something they're fluent in, they will do them.
My tasks to the manager were: I need you to be on this call with the client, and I need you to get a formal agreement on our scope, so that we're not getting yelled at for not delivering something we don't believe was agreed upon.
This worked. The manager started to show up, only on the meetings with the client, sometimes without enough context, although I started preparing the context for him and that worked well. He was able to defend us. He had great charisma. He gave us a better division of responsibilities and ownership, at least during the calls with the client. This gave us stability and some breathing room, and some awareness of, for example, that if infrastructure is on the client side, that's not our responsibility. It's the client's work to identify a stakeholder on their side and communicate with that stakeholder, and we need X days or X hours of lead time if a system is to be active on a given date.
That stayed with me. It was good mentorship: if your boss is really busy, you may give them tasks, not the other way around, and as long as those tasks are well defined, they may still be able to help you.
### The handoff
Finally, the cooperation between our corporation and theirs ended for commercial reasons, and a different consulting company took over the project. I made sure to do a good handover. At that point I felt some urge, and some frustration, to do a sloppy job. Instead I made sure the documentation was good. I organized and proposed a few handover sessions, used screen recordings and screen sharing, and negotiated that the result of those sessions would be them signing that they had received the know-how to continue the project.
Nobody actually asked me for that, neither my company nor the client. I could have just been passive, but I chose this instead, because I felt that's professional.
Two years later, we started working with the same client again, and we had some more projects from them. I can't know whether me taking care to do the handoff in a really nice manner influenced this decision, but I believe so.
### Lessons
1.  If your boss has no time, give tasks to your boss. If the tasks are well defined and they get concise context on what you need them to do, they may really appreciate it and help you. Don't assume that leadership or managing only goes in one direction.
2.  Don't work over weekends and in the evenings, and don't assume you're going to be appreciated, because that is context dependent. Go the extra mile only when you know it really makes a difference. If I had put in 70 percent of the effort, nobody would have minded, and I would have been in better shape. Do your work, but this is not a sprint. You want to be really good at your work 20 years from now, not burned out in three years. Do as much as is expected or a tiny bit more, and don't crunch when nobody expects you to.
3.  Always be professional. Whether or not you're going to be appreciated, leave things well documented and make sure the people who inherit your work get it in good shape. Even if nobody appreciates it at the moment, they will remember you well. You will also remember that you did a good job, and you can trust yourself. Your teammates will remember too, and karma comes back.