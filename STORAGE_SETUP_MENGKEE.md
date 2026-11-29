# 🧾 付款收据 存到 Supabase Storage（一次性设置）

作用：店长上传的转账收据，改成存到 Supabase 云端储存，按「分店 / 供应商 / 月份」自动归档，省空间、方便会计查。

## 一步搞定（在 Supabase → SQL Editor 贴上运行）

```sql
-- 建收据储存桶 receipts（私有）。只建桶，不装权限规则。
insert into storage.buckets (id, name, public)
  values ('receipts','receipts', false)
  on conflict (id) do nothing;

-- 清掉早期版本留下的「任何登录的人都能读写」宽松规则（如果还在的话）
drop policy if exists "receipts authed all" on storage.objects;
```

**建完桶之后，一定要再跑一次 `store-lock.sql`**（Supabase → SQL Editor）。它会给这个桶装上权限规则：
有「应付账款」权限的岗位（执行董事、人事经理、运营经理、店面经理、店长、厨师长、中央经理）才能看和上传，
删除只给执行董事、人事经理、运营经理。没跑这一步，别人读不到也传不上收据（安全的默认）。
跑完后用「安全检查」确认：付款收据规则应该是 4 条。

看到 Success 就完成。之后店长在付款时上传的收据会自动存到：
`receipts / <分店> / <供应商> / <年-月> / <时间>.jpg`

> 桶设为**私有**；网页查看收据时用「限时签名链接」打开，外人拿不到。
> 若没做这步，系统会自动退回把收据**内嵌**存在资料里（仍可用，只是较占空间）。

## 上传限制
- 只接受 **图片(JPG / PNG)**，**5MB 以下**（上传框已有提示；系统还会自动压缩到约 1400px）。
